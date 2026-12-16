impl days_between(earlier: str, later: date) -> int {
    return (later - parse_day(earlier)).days;
}

impl last_watered(p: Planting) -> str {
    return p.watered or p.planted;
}

impl needs_water(today: date) -> list[Planting] {
    return [
        p
        for p in all_plantings()
        if days_between(last_watered(p), today) >= plant_of(p).water_every
    ];
}

impl ready_to_harvest(today: date) -> list[Planting] {
    return [
        p
        for p in all_plantings()
        if days_between(p.planted, today) >= plant_of(p).harvest_after
    ];
}

impl fits(bed: str) -> list[Fit] {
    b = find_bed(bed);
    there = [plant_of(p) for p in plantings_in(b)];
    found: list[Fit] = [];
    for candidate in plants() {
        fit = Fit(name=candidate.name);
        for other in there {
            if helps(candidate, other) and other.name not in fit.helps {
                fit.helps.append(other.name);
            }
            if helps(other, candidate) and other.name not in fit.helped_by {
                fit.helped_by.append(other.name);
            }
        }
        fit.trouble = harmful_neighbours(b, candidate);
        found.append(fit);
    }
    return sorted(
        found,
        key=lambda (f: Fit) -> tuple[int, int, str] {
            (len(f.trouble), -(len(f.helps) + len(f.helped_by)), f.name)
        },
    );
}

impl neighbours(plant: str) -> Companions {
    p = find_plant(plant);
    answer = Companions(plant=p.name);
    for other in plants() {
        if other is p {
            continue;
        }
        if harms(p, other) or harms(other, p) {
            answer.bad.append(other.name);
        } elif helps(p, other) or helps(other, p) {
            answer.good.append(other.name);
        } else {
            answer.neutral.append(other.name);
        }
    }
    return answer;
}

impl Affected.start with Root entry {
    visit [-->][?:Bed];
}

impl Affected.at_bed with Bed entry {
    if self.bed and here is not find_bed(self.bed) {
        return;
    }
    removed = [p for p in plantings_in(here) if plant_of(p).name == self.plant];
    for p in removed {
        self.seen.add(jid(p));
    }
    visit removed;
}

impl Affected.at_planting with Planting entry {
    helper = plant_of(here);
    targets = [helper ->:Helps:->];
    for mate in plantings_in(bed_of(here)) {
        if plant_of(mate) in targets and jid(mate) not in self.seen {
            self.seen.add(jid(mate));
            self.found.append(mate);
            visit mate;
        }
    }
}

impl affected(plant: str, bed: str = "") -> list[Planting] {
    p = find_plant(plant);
    if bed {
        b = find_bed(bed);
        if not [x for x in plantings_in(b) if plant_of(x) is p] {
            raise NotFound(f"there is no {p.name} in {b.name}");
        }
    }
    return (root spawn Affected(plant=p.name, bed=bed)).found;
}

impl water_text(today: date) -> str {
    due = needs_water(today);
    if not due {
        return f"Nothing needs water on {today.isoformat()}.";
    }
    lines = [f"Needs water on {today.isoformat()}:"];
    for p in due {
        late = days_between(last_watered(p), today) - plant_of(p).water_every;
        why = "due today" if late == 0 else f"{late} days overdue" if late > 1 else "1 day overdue";
        lines.append(
            f"  {p.count} {plant_of(p).name} in {bed_of(p).name} ({why}; last watered "
            f"{last_watered(p)})",
        );
    }
    return "\n".join(lines);
}

impl harvest_text(today: date) -> str {
    ready = ready_to_harvest(today);
    if not ready {
        return f"Nothing is ready to harvest on {today.isoformat()}.";
    }
    lines = [f"Ready to harvest on {today.isoformat()}:"];
    for p in ready {
        lines.append(
            f"  {p.count} {plant_of(p).name} in {bed_of(p).name} (planted {p.planted}, "
            f"{days_between(p.planted, today)} days ago)",
        );
    }
    return "\n".join(lines);
}

impl fits_text(bed: str) -> str {
    b = find_bed(bed);
    room = b.room - used(b);
    all_fits = fits(bed);
    lines = [f"{b.name} has room for {room} more."];
    if room == 0 {
        lines.append("It is full: take something out before planting more.");
    }
    good = [f for f in all_fits if not f.trouble];
    bad = [f for f in all_fits if f.trouble];
    lines.append("Can go in:");
    for f in good {
        notes: list[str] = [];
        if f.helps {
            notes.append("helps " + ", ".join(f.helps));
        }
        if f.helped_by {
            notes.append("helped by " + ", ".join(f.helped_by));
        }
        lines.append(f"  {f.name}" + (f" ({'; '.join(notes)})" if notes else ""));
    }
    if bad {
        lines.append("Keep out:");
        for f in bad {
            lines.append(f"  {f.name} ({'; '.join(f.trouble)})");
        }
    }
    return "\n".join(lines);
}

impl neighbours_text(plant: str) -> str {
    c = neighbours(plant);
    lines = [f"Next to {c.plant}:"];
    lines.append("  good: " + (", ".join(c.good) or "none known"));
    lines.append("  bad: " + (", ".join(c.bad) or "none known"));
    lines.append("  no known effect: " + (", ".join(c.neutral) or "none"));
    return "\n".join(lines);
}

impl affected_text(plant: str, bed: str = "") -> str {
    p = find_plant(plant);
    hit = affected(plant, bed);
    place = f" from {find_bed(bed).name}" if bed else "";
    if not [x for x in all_plantings() if plant_of(x) is p] {
        return f"No {p.name} is planted, so removing it affects nothing.";
    }
    if not hit {
        return f"Removing {p.name}{place} affects no other planting.";
    }
    lines = [f"Removing {p.name}{place} affects:"];
    for x in hit {
        lines.append(f"  {x.count} {plant_of(x).name} in {bed_of(x).name}");
    }
    return "\n".join(lines);
}

impl show_beds -> str {
    if not beds() {
        return "No beds yet. Add one with: plotkeeper add-bed NAME ROOM";
    }
    return "\n".join([f"{b.name}: {used(b)} of {b.room} planted" for b in beds()]);
}

impl show_bed(called: str) -> str {
    b = find_bed(called);
    lines = [f"{b.name}: {used(b)} of {b.room} planted"];
    for p in plantings_in(b) {
        line = f"  {p.count} {plant_of(p).name}, planted {p.planted}";
        if p.watered {
            line += f", last watered {p.watered}";
        }
        lines.append(line);
    }
    if not plantings_in(b) {
        lines.append("  nothing planted");
    }
    return "\n".join(lines);
}

impl show_plants -> str {
    return "\n".join([
        f"{p.name}: water every {p.water_every} days, ready {p.harvest_after} days after planting"
        for p in plants()
    ]);
}

impl show_pairs(only: str) -> str {
    chosen = pairs();
    if only {
        name = find_plant(only).name;
        chosen = [x for x in chosen if x[0] == name or x[2] == name];
    }
    if not chosen {
        return "No pairs.";
    }
    return "\n".join([f"{a} {how} {b}" for (a, how, b) in chosen]);
}

impl show_plantings -> str {
    found = all_plantings();
    if not found {
        return "Nothing is planted.";
    }
    return "\n".join([describe_planting(p) for p in found]);
}

impl planting_labels(found: list[Planting]) -> list[str] {
    return [f"{plant_of(p).name}@{bed_of(p).name}" for p in found];
}
