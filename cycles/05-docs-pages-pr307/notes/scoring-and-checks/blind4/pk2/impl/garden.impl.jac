impl tidy(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl today -> date {
    fixed = os.environ.get("PLOTKEEPER_TODAY", "");
    if fixed {
        return parse_day(fixed);
    }
    return date.today();
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise BadValue(f"'{text}' is not a date; write it as YYYY-MM-DD");
    }
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl find_bed(name: str) -> Bed {
    wanted = tidy(name);
    for b in all_beds() {
        if tidy(b.name) == wanted {
            return b;
        }
    }
    if wanted.isdigit() {
        for b in all_beds() {
            if tidy(b.name) == "bed " + wanted {
                return b;
            }
        }
    }
    known = ", ".join([b.name for b in all_beds()]) or "none yet";
    raise UnknownName(f"there is no bed named '{name}' (beds: {known})");
}

impl find_plant(name: str) -> Plant {
    wanted = tidy(name);
    tries = [wanted];
    if wanted.endswith("oes") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        for p in all_plants() {
            if p.name == t {
                return p;
            }
        }
    }
    raise UnknownName(f"there is no plant named '{name}' (see `plotkeeper plants`)");
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in all_beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl plants_in(bed: Bed) -> list[Plant] {
    found: list[Plant] = [];
    for p in plantings_in(bed) {
        pl = plant_of(p);
        if pl not in found {
            found.append(pl);
        }
    }
    return found;
}

impl conflicts(bed: Bed, plant: Plant) -> list[str] {
    found: list[str] = [];
    for other in plants_in(bed) {
        if harms(plant, other) {
            found.append(f"{plant.name} harms {other.name}");
        }
        if harms(other, plant) {
            found.append(f"{other.name} harms {plant.name}");
        }
    }
    return found;
}

impl clear_garden {
    for n in [root -->] {
        root del --> n;
    }
}

impl new_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    return root ++> Plant(name=name, water_every=water_every, harvest_after=harvest_after);
}

impl new_bed(name: str, room: int) -> Bed {
    return root ++> Bed(name=name, room=room);
}

impl link(a: Plant, kind: str, b: Plant) {
    if kind == "helps" {
        a +>:Helps:+> b;
    } else {
        a +>:Harms:+> b;
    }
}

impl seed_builtin {
    for (name, water_every, harvest_after) in BUILTIN_PLANTS {
        new_plant(name, water_every, harvest_after);
    }
    for (a, kind, b) in BUILTIN_PAIRS {
        link(find_plant(a), kind, find_plant(b));
    }
}

impl add_bed(name: str, room: int) -> str {
    clean = " ".join(name.strip().split());
    if not clean {
        raise BadValue("a bed needs a name");
    }
    if room < 1 {
        raise BadValue("a bed needs room for at least 1 plant");
    }
    if tidy(clean) in [tidy(b.name) for b in all_beds()] {
        raise Refused(f"there is a bed named '{clean}' already");
    }
    new_bed(clean, room);
    return f"Added bed '{clean}' with room for {room} plants.";
}

impl remove_bed(name: str) -> str {
    bed = find_bed(name);
    gone = plantings_in(bed);
    for p in gone {
        bed del ->:Holds:-> p;
    }
    root del --> bed;
    if gone {
        return f"Removed bed '{bed.name}' and its {len(gone)} "
            f"planting{'' if len(gone) == 1 else 's'}.";
    }
    return f"Removed bed '{bed.name}'.";
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> str {
    clean = tidy(name);
    if not clean {
        raise BadValue("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise BadValue("days between watering and days to harvest are at least 1");
    }
    if clean in [p.name for p in all_plants()] {
        raise Refused(f"there is a plant named '{clean}' already");
    }
    new_plant(clean, water_every, harvest_after);
    return f"Added {clean}: water every {water_every} days, ready {harvest_after} days after "
        f"planting.";
}

impl add_pair(first: str, kind: str, second: str, both_ways: bool = False) -> str {
    how = tidy(kind);
    if how not in ["helps", "harms"] {
        raise BadValue(f"'{kind}' is neither 'helps' nor 'harms'");
    }
    a = find_plant(first);
    b = find_plant(second);
    if a == b {
        raise BadValue("a plant cannot be paired with itself");
    }
    said: list[str] = [];
    for (x, y) in ([(a, b), (b, a)] if both_ways else [(a, b)]) {
        if how == "helps" and helps(x, y) or how == "harms" and harms(x, y) {
            said.append(f"{x.name} {how} {y.name} already.");
            continue;
        }
        if how == "helps" and harms(x, y) {
            x del ->:Harms:-> y;
        }
        if how == "harms" and helps(x, y) {
            x del ->:Helps:-> y;
        }
        link(x, how, y);
        said.append(f"Noted: {x.name} {how} {y.name}.");
    }
    return " ".join(said);
}

impl plant_in(bed_name: str, plant_name: str, count: int, on: str, anyway: bool = False) -> str {
    if count < 1 {
        raise BadValue("plant at least 1");
    }
    day = parse_day(on).isoformat();
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    free = bed.room - used(bed);
    if count > free {
        raise Refused(f"bed '{bed.name}' has room for {free} more, not {count}");
    }
    bad = conflicts(bed, plant);
    if bad and not anyway {
        raise Harmful(
            f"not planted: in bed '{bed.name}' " + "; ".join(bad) + " (plant anyway to go ahead)"
        );
    }
    p = Planting(count=count, planted=day, watered=day);
    bed +>:Holds:+> p;
    p +>:Of:+> plant;
    note = (" Warning: " + "; ".join(bad) + ".") if bad else "";
    return f"Planted {count} {plant.name} in bed '{bed.name}' on {day}.{note}";
}

impl unplant(bed_name: str, plant_name: str, count: int = 0) -> str {
    if count < 0 {
        raise BadValue("remove at least 1, or all");
    }
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    mine = [p for p in plantings_in(bed) if plant_of(p) == plant];
    there = sum([p.count for p in mine]);
    if there == 0 {
        raise UnknownName(f"bed '{bed.name}' has no {plant.name}");
    }
    left = there if count == 0 else count;
    if left > there {
        raise Refused(f"bed '{bed.name}' has only {there} {plant.name}");
    }
    taken = left;
    for p in sorted(mine, key=lambda (q: Planting) -> str { q.planted }, reverse=True) {
        if left == 0 {
            break;
        }
        if p.count <= left {
            left -= p.count;
            bed del ->:Holds:-> p;
        } else {
            p.count -= left;
            left = 0;
        }
    }
    return f"Removed {taken} {plant.name} from bed '{bed.name}'.";
}

impl mark_watered(bed_name: str, plant_name: str, on: str) -> str {
    day = parse_day(on).isoformat();
    bed = find_bed(bed_name);
    targets = plantings_in(bed);
    if plant_name {
        plant = find_plant(plant_name);
        targets = [p for p in targets if plant_of(p) == plant];
        if not targets {
            raise UnknownName(f"bed '{bed.name}' has no {plant.name}");
        }
    }
    if not targets {
        return f"Bed '{bed.name}' has nothing planted to water.";
    }
    for p in targets {
        p.watered = max(day, p.planted);
    }
    names = sorted(set([plant_of(p).name for p in targets]));
    return f"Watered {', '.join(names)} in bed '{bed.name}' on {day}.";
}
