impl Affected.begin with Garden entry {
    visit self.starts;
}

impl Affected.spread with Planting entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    self.seen.add(key);
    if here.plant() is not self.removed and key in self.helper {
        self.found.append(Effect(planting=here, via=self.helper[key]));
    }
    for other in helped_in_bed(here) {
        if jid(other) not in self.helper and other.plant() is not self.removed {
            self.helper[jid(other)] = here;
        }
    }
    visit helped_in_bed(here);
}

impl helped_in_bed(t: Planting) -> list[Planting] {
    helped = t.plant().helps();
    return [other for other in t.bed().plantings() if other is not t and other.plant() in helped];
}

impl needs_water(g: Garden, on: date) -> list[Planting] {
    due = [t for t in g.plantings() if t.next_water() <= on];
    return sorted(
        due, key=lambda (t: Planting) -> str { t.next_water().isoformat() + t.bed().name }
    );
}

impl ready_to_harvest(g: Garden, on: date) -> list[Planting] {
    ready = [t for t in g.plantings() if t.harvest_on() <= on];
    return sorted(
        ready, key=lambda (t: Planting) -> str { t.harvest_on().isoformat() + t.bed().name }
    );
}

impl what_fits(g: Garden, bed_name: str) -> BedFit {
    b = g.bed(bed_name);
    fit = BedFit(bed=b, good=[], fine=[], bad=[]);
    there: list[Plant] = [];
    for t in b.plantings() {
        if t.plant() not in there {
            there.append(t.plant());
        }
    }
    for p in g.plants() {
        bad = g.conflicts(b, p);
        if bad {
            fit.bad.append(Candidate(plant=p, reasons=bad));
            continue;
        }
        good: list[str] = [];
        for q in there {
            if q is p {
                continue;
            }
            if q in p.helps() {
                good.append(f"it helps the {q.name}");
            }
            if p in q.helps() {
                good.append(f"the {q.name} helps it");
            }
        }
        if good {
            fit.good.append(Candidate(plant=p, reasons=good));
        } else {
            fit.fine.append(Candidate(plant=p, reasons=[]));
        }
    }
    return fit;
}

impl affected_by_removing(g: Garden, plant_name: str, bed_name: str = "") -> list[Effect] {
    p = g.plant(plant_name);
    starts: list[Planting] = [];
    if bed_name.strip() != "" {
        b = g.bed(bed_name);
        starts = [t for t in b.plantings() if t.plant() is p];
    } else {
        starts = [t for t in g.plantings() if t.plant() is p];
    }
    w = g spawn Affected(removed=p, starts=starts, seen=set(), found=[], helper={});
    return w.found;
}

impl water_text(g: Garden, on: date) -> str {
    due = needs_water(g, on);
    if not due {
        return f"Nothing needs water on {on.isoformat()}.";
    }
    lines = [f"Needs water on {on.isoformat()}:"];
    for t in due {
        late = (on - t.next_water()).days;
        when = "due today" if late == 0 else f"{late} day(s) late";
        lines.append(f"  {t.label()}: last watered {t.watered}, {when}");
    }
    return "\n".join(lines);
}

impl harvest_text(g: Garden, on: date) -> str {
    ready = ready_to_harvest(g, on);
    if not ready {
        return f"Nothing is ready to harvest on {on.isoformat()}.";
    }
    lines = [f"Ready to harvest on {on.isoformat()}:"];
    for t in ready {
        lines.append(
            f"  {t.label()}: planted {t.planted}, ready since {t.harvest_on().isoformat()}"
        );
    }
    return "\n".join(lines);
}

impl fits_text(g: Garden, bed_name: str) -> str {
    fit = what_fits(g, bed_name);
    b = fit.bed;
    inside = ", ".join([f"{t.count} {t.plant().name}" for t in b.plantings()]) or "nothing yet";
    lines = [f"{b.name} holds {inside}; room for {b.free()} more of {b.room}."];
    if b.free() <= 0 {
        lines.append("It is full: take something out before planting more.");
    }
    if fit.good {
        lines.append("Good there:");
        for c in fit.good {
            lines.append(f"  {c.plant.name} ({'; '.join(c.reasons)})");
        }
    }
    if fit.fine {
        lines.append("Fine there: " + ", ".join([c.plant.name for c in fit.fine]));
    }
    if fit.bad {
        lines.append("Keep out:");
        for c in fit.bad {
            lines.append(f"  {c.plant.name} ({'; '.join(c.reasons)})");
        }
    }
    return "\n".join(lines);
}

impl affected_text(g: Garden, plant_name: str, bed_name: str = "") -> str {
    p = g.plant(plant_name);
    where = "";
    if bed_name.strip() != "" {
        where = " from " + g.bed(bed_name).name;
    }
    planted = [t for t in g.plantings() if t.plant() is p];
    if bed_name.strip() != "" {
        b = g.bed(bed_name);
        planted = [t for t in planted if t.bed() is b];
    }
    if not planted {
        return f"No {p.name} is planted{where}, so removing it affects nothing.";
    }
    effects = affected_by_removing(g, plant_name, bed_name);
    if not effects {
        return f"Removing {p.name}{where} affects nothing: it helps no planting that shares its "
            f"bed.";
    }
    lines = [f"Removing {p.name}{where} affects {len(effects)} planting(s):"];
    for e in effects {
        lines.append(f"  {e.planting.label()} (helped by the {e.via.plant().name})");
    }
    return "\n".join(lines);
}
