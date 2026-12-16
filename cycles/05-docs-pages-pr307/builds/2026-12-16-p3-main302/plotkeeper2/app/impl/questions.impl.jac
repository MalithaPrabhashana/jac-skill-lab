impl plural(n: int, word: str) -> str {
    return f"{n} {word}" + ("" if n == 1 else "s");
}

impl planting_line(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} (planted {p.planted}, watered {p.watered})";
}

impl beds_text -> str {
    beds = all_beds();
    if not beds {
        return "No beds yet. Add one with `plotkeeper add-bed NAME ROOM`.";
    }
    lines: list[str] = [];
    for b in beds {
        lines.append(f"{b.name}: {used(b)} of {b.room} places used");
        for p in plantings_in(b) {
            lines.append("  " + planting_line(p));
        }
    }
    return "\n".join(lines);
}

impl plants_text -> str {
    lines = ["plant          water every  harvest after"];
    for p in all_plants() {
        lines.append(
            f"{p.name:<14} {plural(p.water_every, 'day'):<12} {plural(p.harvest_after, 'day')}"
        );
    }
    return "\n".join(lines);
}

impl pairs_text(plant_name: str = "") -> str {
    picked = all_plants();
    if plant_name {
        picked = [find_plant(plant_name)];
    }
    lines: list[str] = [];
    for p in all_plants() {
        for q in [p ->:Helps:->] {
            if p in picked or q in picked {
                lines.append(f"{p.name} helps {q.name}");
            }
        }
        for q in [p ->:Harms:->] {
            if p in picked or q in picked {
                lines.append(f"{p.name} harms {q.name}");
            }
        }
    }
    if not lines {
        return "No pairs" + (f" for {picked[0].name}." if plant_name else ".");
    }
    return "\n".join(lines);
}

impl Affected.spread with Planting entry {
    helper = plant_of(here);
    helped = [helper ->:Helps:->];
    for other in plantings_in(bed_of(here)) {
        if plant_of(other) in helped and jid(other) not in self.seen {
            self.seen.add(jid(other));
            self.found.append(other);
            self.via[jid(other)] = helper.name;
            visit other;
        }
    }
}

impl needs_water(on: date) -> list[Planting] {
    due: list[Planting] = [];
    for p in all_plantings() {
        if parse_day(p.planted) <= on
            and (on - parse_day(p.watered)).days >= plant_of(p).water_every
        {
            due.append(p);
        }
    }
    return due;
}

impl ready_to_harvest(on: date) -> list[Planting] {
    return [
        p
        for p in all_plantings()
        if (on - parse_day(p.planted)).days >= plant_of(p).harvest_after
    ];
}

impl water_text(on: str) -> str {
    day = parse_day(on);
    due = needs_water(day);
    if not due {
        return f"Nothing needs water on {day.isoformat()}.";
    }
    lines = [f"Needs water on {day.isoformat()}:"];
    for p in due {
        late = (day - parse_day(p.watered)).days;
        lines.append(
            f"  {bed_of(p).name}: {p.count} {plant_of(p).name} (last watered {p.watered}, "
            f"{plural(late, 'day')} ago; every {plural(plant_of(p).water_every, 'day')})",
        );
    }
    return "\n".join(lines);
}

impl harvest_text(on: str) -> str {
    day = parse_day(on);
    ready = ready_to_harvest(day);
    if not ready {
        return f"Nothing is ready to harvest on {day.isoformat()}.";
    }
    lines = [f"Ready to harvest on {day.isoformat()}:"];
    for p in ready {
        age = (day - parse_day(p.planted)).days;
        lines.append(
            f"  {bed_of(p).name}: {p.count} {plant_of(p).name} (planted {p.planted}, "
            f"{plural(age, 'day')} ago; ready after {plural(plant_of(p).harvest_after, 'day')})",
        );
    }
    return "\n".join(lines);
}

impl what_fits(bed_name: str) -> list[Fit] {
    bed = find_bed(bed_name);
    there = plants_in(bed);
    fits: list[Fit] = [];
    for p in all_plants() {
        bad = conflicts(bed, p);
        if bad {
            fits.append(Fit(plant=p.name, verdict="keep out", reasons=bad));
            continue;
        }
        good: list[str] = [];
        for other in there {
            if helps(p, other) {
                good.append(f"helps {other.name}");
            }
            if helps(other, p) {
                good.append(f"helped by {other.name}");
            }
        }
        fits.append(Fit(plant=p.name, verdict="good" if good else "fine", reasons=good));
    }
    return fits;
}

impl fits_text(bed_name: str) -> str {
    bed = find_bed(bed_name);
    free = bed.room - used(bed);
    there = ", ".join([p.name for p in plants_in(bed)]) or "nothing yet";
    lines = [f"Bed '{bed.name}' holds {there}, with room for {free} more."];
    if free == 0 {
        lines.append("It is full: take something out before planting more.");
    }
    fits = what_fits(bed.name);
    for (verdict, title) in [
        ("good", "Good companions"),
        ("fine", "Fine (no known effect)"),
        ("keep out", "Keep out"),
    ] {
        picked = [f for f in fits if f.verdict == verdict];
        if not picked {
            continue;
        }
        lines.append(f"{title}:");
        for f in picked {
            why = f" ({'; '.join(f.reasons)})" if f.reasons else "";
            lines.append(f"  {f.plant}{why}");
        }
    }
    return "\n".join(lines);
}

impl affected_by(plant_name: str, bed_name: str = "") -> Affected {
    plant = find_plant(plant_name);
    starts = [p for p in all_plantings() if plant_of(p) == plant];
    if bed_name {
        bed = find_bed(bed_name);
        starts = [p for p in starts if bed_of(p) == bed];
    }
    if not starts {
        where = f" in bed '{find_bed(bed_name).name}'" if bed_name else "";
        raise UnknownName(f"no {plant.name} is planted{where}");
    }
    w = Affected(seen=set([jid(p) for p in starts]));
    for s in starts {
        s spawn w;
    }
    return w;
}

impl impact_text(plant_name: str, bed_name: str = "") -> str {
    w = affected_by(plant_name, bed_name);
    plant = find_plant(plant_name);
    if not w.found {
        return f"Removing {plant.name} affects no other planting: it helps nothing planted beside "
            f"it.";
    }
    lines = [f"Removing {plant.name} affects {plural(len(w.found), 'planting')}:"];
    for p in w.found {
        lines.append(
            f"  {bed_of(p).name}: {p.count} {plant_of(p).name} (helped by {w.via[jid(p)]})"
        );
    }
    return "\n".join(lines);
}
