impl Affected.start with Plant entry {
    mine = [here <-:Grows:<-];
    for m in mine {
        self.seen.add(jid(m));
    }
    visit mine;
}

impl Affected.spread with Planting entry {
    kind = plant_of(here);
    b = bed_of(here);
    helped = {x.name for x in [kind ->:Helps:->]};
    nxt: list[Planting] = [];
    for other in plantings_in(b) {
        if jid(other) in self.seen {
            continue;
        }
        if plant_of(other).name in helped {
            self.seen.add(jid(other));
            self.hits.append(
                Hit(bed=b.name, plant=plant_of(other).name, count=other.count, via=kind.name)
            );
            nxt.append(other);
        }
    }
    visit nxt;
}

impl needs_water(today: str) -> list[Due] {
    found: list[Due] = [];
    for p in all_plantings() {
        kind = plant_of(p);
        gap = days_between(p.watered, today);
        if gap >= kind.water_every {
            found.append(
                Due(
                    bed=bed_of(p).name,
                    plant=kind.name,
                    count=p.count,
                    days=gap,
                    late=gap - kind.water_every,
                ),
            );
        }
    }
    return found;
}

impl ready_to_harvest(today: str) -> list[Ready] {
    found: list[Ready] = [];
    for p in all_plantings() {
        kind = plant_of(p);
        age = days_between(p.planted, today);
        if age >= kind.harvest_days {
            found.append(
                Ready(
                    bed=bed_of(p).name,
                    plant=kind.name,
                    count=p.count,
                    planted=p.planted,
                    days_over=age - kind.harvest_days,
                ),
            );
        }
    }
    return found;
}

impl fits(bed: str) -> list[Fit] {
    b = find_bed(bed);
    if room_left(b) <= 0 {
        return [];
    }
    present = [plant_of(p) for p in plantings_in(b)];
    found: list[Fit] = [];
    for kind in sorted(all_plants(), key=lambda (x: Plant) -> str { x.name }) {
        if len(clashes(kind, b)) > 0 {
            continue;
        }
        givers = sorted({o.name for o in present if helps(o, kind)});
        to = sorted({o.name for o in present if helps(kind, o)});
        found.append(Fit(plant=kind.name, helped_by=givers, helps=to));
    }
    return sorted(found, key=lambda (f: Fit) -> int { -(len(f.helped_by) + len(f.helps)) });
}

impl companions(name: str) -> Companions {
    p = find_plant(name);
    everyone = all_plants();
    return Companions(
        plant=p.name,
        helps=sorted([o.name for o in [p ->:Helps:->]]),
        helped_by=sorted([o.name for o in everyone if helps(o, p)]),
        harms=sorted([o.name for o in [p ->:Harms:->]]),
        harmed_by=sorted([o.name for o in everyone if harms(o, p)]),
    );
}

impl affected(name: str) -> list[Hit] {
    p = find_plant(name);
    w = p spawn Affected(origin=p.name);
    return w.hits;
}

impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl show_beds -> str {
    beds = sorted(all_beds(), key=lambda (x: Bed) -> str { x.name });
    if len(beds) == 0 {
        return "No beds yet. Add one with `plotkeeper bed add NAME CAPACITY`.";
    }
    lines: list[str] = [];
    for b in beds {
        inside = [f"{plant_of(p).name} x{p.count}" for p in plantings_in(b)];
        what = ", ".join(inside) if inside else "empty";
        lines.append(f"{b.name}: {used(b)}/{b.capacity} used ({what})");
    }
    return "\n".join(lines);
}

impl show_plants -> str {
    lines: list[str] = [];
    for p in sorted(all_plants(), key=lambda (x: Plant) -> str { x.name }) {
        lines.append(
            f"{p.name}: water every {plural(p.water_every, 'day')}, "
                + f"harvest after {plural(p.harvest_days, 'day')}",
        );
    }
    return "\n".join(lines);
}

impl show_pairs -> str {
    lines: list[str] = [];
    for p in sorted(all_plants(), key=lambda (x: Plant) -> str { x.name }) {
        for o in sorted([x.name for x in [p ->:Helps:->]]) {
            lines.append(f"{p.name} helps {o}");
        }
        for o in sorted([x.name for x in [p ->:Harms:->]]) {
            lines.append(f"{p.name} harms {o}");
        }
    }
    return "\n".join(lines) if lines else "No pairs recorded.";
}

impl show_plantings -> str {
    rows = all_plantings();
    if len(rows) == 0 {
        return "Nothing is planted yet.";
    }
    return "\n".join([
        f"{bed_of(p).name}: {plant_of(p).name} x{p.count}, planted {p.planted}, "
            + f"last watered {p.watered}"
        for p in rows
    ]);
}

impl show_water(today: str) -> str {
    due = needs_water(today);
    if len(due) == 0 {
        return f"Nothing needs water on {today}.";
    }
    lines = [f"Needs water on {today}:"];
    for d in due {
        late = f", {plural(d.late, 'day')} overdue" if d.late > 0 else "";
        lines.append(
            f"  {d.bed}: {d.plant} x{d.count} (last watered {plural(d.days, 'day')} ago{late})"
        );
    }
    return "\n".join(lines);
}

impl show_harvest(today: str) -> str {
    ready = ready_to_harvest(today);
    if len(ready) == 0 {
        return f"Nothing is ready to harvest on {today}.";
    }
    lines = [f"Ready to harvest on {today}:"];
    for r in ready {
        lines.append(f"  {r.bed}: {r.plant} x{r.count} (planted {r.planted})");
    }
    return "\n".join(lines);
}

impl show_fits(bed: str) -> str {
    b = find_bed(bed);
    left = room_left(b);
    if left <= 0 {
        return f"{b.name} is full ({b.capacity}/{b.capacity}).";
    }
    found = fits(bed);
    lines = [
        f"{b.name} has room for {plural(left, 'more plant')}. These get on with what is there:",
    ];
    for f in found {
        notes: list[str] = [];
        if f.helped_by {
            notes.append("helped by " + ", ".join(f.helped_by));
        }
        if f.helps {
            notes.append("helps " + ", ".join(f.helps));
        }
        extra = f" ({'; '.join(notes)})" if notes else "";
        lines.append(f"  {f.plant}{extra}");
    }
    if len(found) == 0 {
        lines.append("  nothing: every plant clashes with something in it");
    }
    return "\n".join(lines);
}

impl show_companions(name: str) -> str {
    c = companions(name);
    def part(label: str, names: list[str]) -> str {
        return f"  {label}: " + (", ".join(names) if names else "none recorded");
    }
    return "\n".join([
        f"{c.plant}:",
        part("helps", c.helps),
        part("is helped by", c.helped_by),
        part("harms", c.harms),
        part("is harmed by", c.harmed_by),
    ]);
}

impl show_affected(name: str) -> str {
    p = find_plant(name);
    hits = affected(name);
    if len(hits) == 0 {
        return f"Removing {p.name} affects no other planting.";
    }
    lines = [f"Removing {p.name} affects:"];
    for h in hits {
        lines.append(f"  {h.bed}: {h.plant} x{h.count} (helped by {h.via})");
    }
    return "\n".join(lines);
}
