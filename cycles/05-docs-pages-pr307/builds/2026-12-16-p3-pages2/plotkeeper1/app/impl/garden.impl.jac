impl default_path -> str {
    return os.path.join(os.getcwd(), "plotkeeper.json");
}

impl seed_starter_garden {
    for (name, water, harvest) in STARTER_PLANTS {
        root ++> Plant(name=name, water_days=water, harvest_days=harvest);
    }
    for (a, b) in STARTER_HELPS {
        find_plant(a) +>:Helps:+> find_plant(b);
    }
    for (a, b) in STARTER_HARMS {
        find_plant(a) +>:Harms:+> find_plant(b);
    }
}

impl open_garden(path: str) {
    garden_path = path;
    for bed in all_beds() {
        for held_p in plantings_in(bed) {
            del held_p;
        }
        del bed;
    }
    for plant in [root --> [?:Plant]] {
        del plant;
    }
    if not os.path.exists(path) {
        seed_starter_garden();
        return;
    }
    kept: any = None;
    try {
        with open(path) as f {
            kept = json.load(f);
        }
    } except ValueError as e {
        raise GardenError(f"{path} is not a garden file Plotkeeper can read: {e}");
    }
    for p in kept["plants"] {
        root ++> Plant(
            name=str(p["name"]),
            water_days=int(p["water_days"]),
            harvest_days=int(p["harvest_days"]),
        );
    }
    for pair in kept["pairs"] {
        a = find_plant(str(pair["a"]));
        b = find_plant(str(pair["b"]));
        if str(pair["kind"]) == "helps" {
            a +>:Helps:+> b;
        } else {
            a +>:Harms:+> b;
        }
    }
    for kept_bed in kept["beds"] {
        bed = root ++> Bed(name=str(kept_bed["name"]), room=int(kept_bed["room"]));
        for p in kept_bed["plantings"] {
            planting = bed +>:Holds:+> Planting(
                count=int(p["count"]),
                planted=date.fromisoformat(str(p["planted"])),
                watered=date.fromisoformat(str(p["watered"])),
            );
            planting +>:Grows:+> find_plant(str(p["plant"]));
        }
    }
}

impl save_garden {
    plants: list[dict[str, any]] = [];
    pairs: list[dict[str, any]] = [];
    for p in all_plants() {
        plants.append({"name": p.name, "water_days": p.water_days, "harvest_days": p.harvest_days});
        for other in [p ->:Helps:->] {
            pairs.append({"a": p.name, "kind": "helps", "b": other.name});
        }
        for other in [p ->:Harms:->] {
            pairs.append({"a": p.name, "kind": "harms", "b": other.name});
        }
    }
    beds: list[dict[str, any]] = [];
    for bed in all_beds() {
        held: list[dict[str, any]] = [];
        for held_p in plantings_in(bed) {
            held.append({
                "plant": plant_of(held_p).name,
                "count": held_p.count,
                "planted": held_p.planted.isoformat(),
                "watered": held_p.watered.isoformat(),
            });
        }
        beds.append({"name": bed.name, "room": bed.room, "plantings": held});
    }
    kept: dict[str, any] = {"plants": plants, "pairs": pairs, "beds": beds};
    partial = garden_path + ".partial";
    with open(partial, "w") as f {
        json.dump(kept, f, indent=2);
        f.write("\n");
    }
    os.replace(partial, garden_path);
}

impl all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl same_name(a: str, b: str) -> bool {
    return a.strip().casefold() == b.strip().casefold();
}

impl find_bed(called: str) -> Bed {
    for bed in all_beds() {
        if same_name(bed.name, called) {
            return bed;
        }
    }
    known = ", ".join([b.name for b in all_beds()]) or "none yet";
    raise UnknownName(f"there is no bed called '{called}' (beds: {known})");
}

impl plant_or_none(called: str) -> Plant | None {
    wanted = called.strip().casefold();
    tries = [wanted];
    if wanted.endswith("oes") or wanted.endswith("shes") or wanted.endswith("ches") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("ies") {
        tries.append(wanted[:-3] + "y");
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        for p in [root --> [?:Plant]] {
            if p.name.casefold() == t {
                return p;
            }
        }
    }
    return None;
}

impl find_plant(called: str) -> Plant {
    found = plant_or_none(called);
    if found is None {
        known = ", ".join([p.name for p in all_plants()]) or "none yet";
        raise UnknownName(f"there is no plant called '{called}' (plants: {known})");
    }
    return found;
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Grows:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for bed in all_beds() {
        found.extend(plantings_in(bed));
    }
    return found;
}

impl room_used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl clashes(bed: Bed, newcomer: Plant) -> list[str] {
    found: list[str] = [];
    for p in plantings_in(bed) {
        there = plant_of(p);
        if harms(newcomer, there) {
            line = f"{newcomer.name} harms {there.name}";
        } elif harms(there, newcomer) {
            line = f"{there.name} harms {newcomer.name}";
        } else {
            continue;
        }
        if line not in found {
            found.append(line);
        }
    }
    return found;
}

impl add_bed(name: str, room: int) -> Bed {
    if not name.strip() {
        raise GardenError("a bed needs a name");
    }
    if room < 1 {
        raise GardenError("a bed needs room for at least one plant");
    }
    for bed in all_beds() {
        if same_name(bed.name, name) {
            raise GardenError(f"there is already a bed called '{bed.name}'");
        }
    }
    return root ++> Bed(name=name.strip(), room=room);
}

impl remove_bed(name: str) -> int {
    bed = find_bed(name);
    held = plantings_in(bed);
    for p in held {
        del p;
    }
    del bed;
    return len(held);
}

impl resize_bed(name: str, room: int) -> Bed {
    bed = find_bed(name);
    if room < room_used(bed) {
        raise GardenError(f"{bed.name} already holds {room_used(bed)} plants, more than {room}");
    }
    if room < 1 {
        raise GardenError("a bed needs room for at least one plant");
    }
    bed.room = room;
    return bed;
}

impl add_plant(name: str, water_days: int, harvest_days: int) -> Plant {
    clean = name.strip().casefold();
    if not clean {
        raise GardenError("a plant needs a name");
    }
    if water_days < 1 or harvest_days < 1 {
        raise GardenError("days between watering and days to harvest must each be at least 1");
    }
    for p in [root --> [?:Plant]] {
        if p.name == clean {
            raise GardenError(f"there is already a plant called '{clean}'");
        }
    }
    return root ++> Plant(name=clean, water_days=water_days, harvest_days=harvest_days);
}

impl add_pair(first: str, helpful: bool, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a is b {
        raise GardenError("a plant cannot help or harm itself");
    }
    if helpful {
        if harms(a, b) {
            raise GardenError(f"{a.name} is already listed as harming {b.name}");
        }
        if not helps(a, b) {
            a +>:Helps:+> b;
        }
        return f"{a.name} helps {b.name}";
    }
    if helps(a, b) {
        raise GardenError(f"{a.name} is already listed as helping {b.name}");
    }
    if not harms(a, b) {
        a +>:Harms:+> b;
    }
    return f"{a.name} harms {b.name}";
}

impl plant_in(bed_name: str, plant_name: str, count: int, on: date, anyway: bool) -> Planting {
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    if count < 1 {
        raise GardenError("plant at least one");
    }
    left = bed.room - room_used(bed);
    if count > left {
        raise GardenError(f"{bed.name} has room for {left} more, not {count}");
    }
    trouble = clashes(bed, plant);
    if trouble and not anyway {
        raise Clash(f"{'; '.join(trouble)} in {bed.name}");
    }
    planting = bed +>:Holds:+> Planting(count=count, planted=on, watered=on);
    planting +>:Grows:+> plant;
    return planting;
}

impl unplant(bed_name: str, plant_name: str) -> int {
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    removed = 0;
    for p in plantings_in(bed) {
        if plant_of(p) is plant {
            removed += p.count;
            del p;
        }
    }
    if removed == 0 {
        raise GardenError(f"{bed.name} has no {plant.name}");
    }
    return removed;
}

impl water(bed_name: str, plant_name: str, on: date) -> int {
    bed = find_bed(bed_name);
    plant: Plant | None = None;
    if plant_name {
        plant = find_plant(plant_name);
    }
    watered = 0;
    for p in plantings_in(bed) {
        if plant is None or plant_of(p) is plant {
            p.watered = on;
            watered += 1;
        }
    }
    if watered == 0 {
        raise GardenError(
            f"{bed.name} has nothing to water"
                if plant is None
                else f"{bed.name} has no {plant_name}",
        );
    }
    return watered;
}

impl describe_planting(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} in {bed_of(p).name}, planted {p.planted.isoformat()}";
}

impl describe_beds -> str {
    beds = all_beds();
    if not beds {
        return "No beds yet.";
    }
    lines: list[str] = [];
    for bed in beds {
        lines.append(f"{bed.name}: {room_used(bed)} of {bed.room} places used");
        for p in plantings_in(bed) {
            lines.append(
                f"  {p.count} {plant_of(p).name}, planted {p.planted.isoformat()}, last watered "
                f"{p.watered.isoformat()}",
            );
        }
    }
    return "\n".join(lines);
}

impl describe_plants -> str {
    lines = [f"{'plant':<12} {'water every':>12} {'harvest after':>14}"];
    for p in all_plants() {
        lines.append(
            f"{p.name:<12} {str(p.water_days) + ' days':>12} {str(p.harvest_days) + ' days':>14}"
        );
    }
    return "\n".join(lines);
}

impl describe_pairs(plant_name: str) -> str {
    lines: list[str] = [];
    if plant_name {
        p = find_plant(plant_name);
        lines.append(
            f"{p.name} helps: {', '.join([o.name for o in [p ->:Helps:->]]) or 'nothing listed'}"
        );
        lines.append(
            f"{p.name} is helped by: "
            f"{', '.join([o.name for o in [p <-:Helps:<-]]) or 'nothing listed'}",
        );
        lines.append(
            f"{p.name} harms: {', '.join([o.name for o in [p ->:Harms:->]]) or 'nothing listed'}"
        );
        lines.append(
            f"{p.name} is harmed by: "
            f"{', '.join([o.name for o in [p <-:Harms:<-]]) or 'nothing listed'}",
        );
        return "\n".join(lines);
    }
    for p in all_plants() {
        for o in [p ->:Helps:->] {
            lines.append(f"{p.name} helps {o.name}");
        }
    }
    for p in all_plants() {
        for o in [p ->:Harms:->] {
            lines.append(f"{p.name} harms {o.name}");
        }
    }
    return "\n".join(lines) or "No pairs listed.";
}

impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}
