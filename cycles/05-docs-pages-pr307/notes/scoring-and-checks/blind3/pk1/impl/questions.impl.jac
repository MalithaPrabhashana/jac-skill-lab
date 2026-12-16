impl HelpChain.begin with Root entry {
    for p in self.starts {
        self.seen.add(jid(p));
    }
    visit self.starts;
}

impl HelpChain.follow with Planting entry {
    helper = plant_of(here);
    helped = [helper ->:Helps:->];
    for q in plantings_in(bed_of(here)) {
        if jid(q) in self.seen {
            continue;
        }
        kind = plant_of(q);
        if kind in helped {
            self.seen.add(jid(q));
            self.found.append(Affected(bed_of(q).name, kind.name, q.count, helper.name));
            visit q;
        }
    }
}

impl needs_water(today: str = "") -> list[WaterDue] {
    day = parse_day(day_or_today(today));
    due: list[WaterDue] = [];
    for p in plantings() {
        kind = plant_of(p);
        last = parse_day(p.watered);
        next_due = last + timedelta(days=kind.water_every);
        if next_due <= day {
            due.append(
                WaterDue(bed_of(p).name, kind.name, p.count, p.watered, (day - next_due).days)
            );
        }
    }
    return sorted(
        due, key=lambda (w: WaterDue) -> tuple[int, str, str] { (-w.overdue, w.bed, w.plant) }
    );
}

impl ready_to_harvest(today: str = "") -> list[Ready] {
    day = parse_day(day_or_today(today));
    ready: list[Ready] = [];
    for p in plantings() {
        kind = plant_of(p);
        on = parse_day(p.planted) + timedelta(days=kind.days_to_harvest);
        if on <= day {
            ready.append(Ready(bed_of(p).name, kind.name, p.count, p.planted, on.isoformat()));
        }
    }
    return sorted(
        ready, key=lambda (r: Ready) -> tuple[str, str, str] { (r.ready_on, r.bed, r.plant) }
    );
}

impl what_fits(bed_name: str) -> Fit {
    b = find_bed(bed_name);
    there = [plant_of(p) for p in plantings_in(b)];
    fit = Fit(bed=b.name, room=b.capacity - used(b));
    for kind in plants() {
        bad = clashes(kind, b);
        if bad {
            fit.choices.append(
                Choice(kind.name, "bad", [f"{c.harmer} harms {c.harmed}" for c in bad])
            );
            continue;
        }
        reasons: list[str] = [];
        for other in there {
            if other is kind {
                continue;
            }
            if helps(kind, other) {
                reasons.append(f"helps {other.name}");
            }
            if helps(other, kind) {
                reasons.append(f"helped by {other.name}");
            }
        }
        reasons = sorted(set(reasons));
        if kind in there {
            reasons.append("already growing here");
        }
        verdict = "good" if [r for r in reasons if r.startswith("help")] else "fine";
        fit.choices.append(Choice(kind.name, verdict, reasons));
    }
    return fit;
}

impl affected_by_removing(plant_name: str, bed_name: str = "") -> list[Affected] {
    kind = find_plant(plant_name);
    chosen = [find_bed(bed_name)] if bed_name.strip() else beds();
    starts: list[Planting] = [];
    for b in chosen {
        starts.extend([p for p in plantings_in(b) if plant_of(p) is kind]);
    }
    if not starts {
        where = f"bed '{chosen[0].name}'" if bed_name.strip() else "the garden";
        raise NotFound(f"no {kind.name} is planted in {where}");
    }
    walk = root spawn HelpChain(starts=starts);
    return walk.found;
}

impl show_water(today: str = "") -> str {
    due = needs_water(today);
    if not due {
        return "Nothing needs water today.";
    }
    lines = ["Needs water:"];
    for w in due {
        late = f", {plural(w.overdue, 'day')} overdue" if w.overdue > 0 else "";
        lines.append(f"  {w.bed}: {plural(w.count, w.plant)} (last watered {w.watered}{late})");
    }
    return "\n".join(lines);
}

impl show_harvest(today: str = "") -> str {
    ready = ready_to_harvest(today);
    if not ready {
        return "Nothing is ready to harvest yet.";
    }
    lines = ["Ready to harvest:"];
    for r in ready {
        lines.append(
            f"  {r.bed}: {plural(r.count, r.plant)} (planted {r.planted}, ready since {r.ready_on})"
        );
    }
    return "\n".join(lines);
}

impl show_fits(bed_name: str) -> str {
    fit = what_fits(bed_name);
    if fit.room <= 0 {
        return f"{fit.bed} is full: take something out before planting more.";
    }
    lines = [f"{fit.bed} has room for {plural(fit.room, 'more plant')}."];
    good = [c for c in fit.choices if c.verdict == "good"];
    fine = [c for c in fit.choices if c.verdict == "fine"];
    bad = [c for c in fit.choices if c.verdict == "bad"];
    if good {
        lines.append("Good companions here:");
        for c in good {
            lines.append(f"  {c.plant} ({', '.join(c.reasons)})");
        }
    }
    if fine {
        lines.append("Also fine: " + ", ".join([c.plant for c in fine]));
    }
    if bad {
        lines.append("Keep out of this bed:");
        for c in bad {
            lines.append(f"  {c.plant} ({', '.join(c.reasons)})");
        }
    }
    return "\n".join(lines);
}

impl show_affected(plant_name: str, bed_name: str = "") -> str {
    found = affected_by_removing(plant_name, bed_name);
    kind = find_plant(plant_name).name;
    where = f" from {find_bed(bed_name).name}" if bed_name.strip() else "";
    if not found {
        return f"Removing {kind}{where} affects no other planting: it helps nothing planted beside "
            f"it.";
    }
    lines = [f"Removing {kind}{where} affects:"];
    for a in found {
        lines.append(f"  {a.bed}: {plural(a.count, a.plant)} (helped by {a.helped_by})");
    }
    return "\n".join(lines);
}
