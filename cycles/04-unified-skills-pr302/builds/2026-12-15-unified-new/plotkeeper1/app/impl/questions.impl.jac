impl needs_water(today: date) -> list[Planting] {
    return [p for p in plantings() if days_from(p.watered, plant_of(p).water_every) <= today];
}

impl ready_to_harvest(today: date) -> list[Planting] {
    return [p for p in plantings() if days_from(p.planted, plant_of(p).harvest_after) <= today];
}

impl what_fits(bed: str) -> list[Candidate] {
    b = find_bed(bed);
    present = {plant_of(p).name for p in plantings_in(b)};
    neighbours = [find_plant(name) for name in sorted(present)];
    found: list[Candidate] = [];
    for p in sorted(plants(), key=lambda (q: Plant) -> str { q.name }) {
        if len(harm_with(p, b)) > 0 {
            continue;
        }
        good: list[str] = [];
        for n in neighbours {
            if n.name == p.name {
                continue;
            }
            if helps(p, n) {
                good.append(f"helps {n.name}");
            }
            if helps(n, p) {
                good.append(f"helped by {n.name}");
            }
        }
        found.append(Candidate(plant=p.name, good=good, present=p.name in present));
    }
    return sorted(found, key=lambda (c: Candidate) -> int { -len(c.good) });
}

impl Affected.begin with Root entry {
    for s in self.starts {
        self.seen.add(s.id);
    }
    visit self.starts;
}

impl Affected.spread with Planting entry {
    giver = plant_of(here);
    helped = {p.name for p in [giver ->:Helps:->]};
    for other in plantings_in(bed_of(here)) {
        if other.id in self.seen or plant_of(other).name not in helped {
            continue;
        }
        self.seen.add(other.id);
        self.found.append(other);
        visit other;
    }
}

impl affected_by(plant: str, bed: str = "") -> list[Planting] {
    p = find_plant(plant);
    starts = [x for x in plantings() if plant_of(x).name == p.name];
    if bed != "" {
        b = find_bed(bed);
        starts = [x for x in starts if bed_of(x).name == b.name];
    }
    walk = root spawn Affected(starts=starts);
    return walk.found;
}

impl water_text(today: date) -> str {
    due = needs_water(today);
    if len(due) == 0 {
        return f"Nothing needs water on {day_text(today)}.";
    }
    lines = [f"Needs water on {day_text(today)}:"];
    for p in due {
        late = (today - days_from(p.watered, plant_of(p).water_every)).days;
        note = f" ({late} day{'s' if late != 1 else ''} overdue)" if late > 0 else "";
        lines.append(
            f"  #{p.id} {p.count} {plant_of(p).name} in {bed_of(p).name}, last watered "
            f"{p.watered}{note}",
        );
    }
    return "\n".join(lines);
}

impl harvest_text(today: date) -> str {
    ready = ready_to_harvest(today);
    if len(ready) == 0 {
        return f"Nothing is ready to harvest on {day_text(today)}.";
    }
    lines = [f"Ready to harvest on {day_text(today)}:"];
    for p in ready {
        since = day_text(days_from(p.planted, plant_of(p).harvest_after));
        lines.append(
            f"  #{p.id} {p.count} {plant_of(p).name} in {bed_of(p).name}, ready since {since}"
        );
    }
    return "\n".join(lines);
}

impl fits_text(bed: str) -> str {
    b = find_bed(bed);
    free = b.room - used_room(b);
    room = f"{b.name} has room for {free} more of {b.room}."
        if free > 0
        else f"{b.name} is full: all {b.room} places are used.";
    found = what_fits(bed);
    if len(found) == 0 {
        return room + "\nNothing Plotkeeper knows can go there without harm.";
    }
    lines = [room, "Plants that can go there without harm:"];
    for c in found {
        notes = list(c.good);
        if c.present {
            notes.append("already there");
        }
        extra = f" ({', '.join(notes)})" if len(notes) > 0 else "";
        lines.append(f"  {c.plant}{extra}");
    }
    return "\n".join(lines);
}

impl affected_text(plant: str, bed: str = "") -> str {
    p = find_plant(plant);
    where = f" in {find_bed(bed).name}" if bed != "" else "";
    found = affected_by(plant, bed);
    planted = [x for x in plantings() if plant_of(x).name == p.name];
    if bed != "" {
        planted = [x for x in planted if bed_of(x).name == find_bed(bed).name];
    }
    if len(planted) == 0 {
        return f"There is no {p.name} planted{where}, so removing it affects nothing.";
    }
    if len(found) == 0 {
        return f"Removing the {p.name}{where} affects no other planting.";
    }
    lines = [f"Removing the {p.name}{where} affects:"];
    for x in found {
        lines.append(f"  {planting_text(x)}");
    }
    return "\n".join(lines);
}
