impl parse_day(text: str) -> date {
    if text.strip() == "" {
        return date.today();
    }
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise BadValue(f"'{text}' is not a date like 2026-05-01");
    }
}

impl same_name(a: str, b: str) -> bool {
    return " ".join(a.lower().split()) == " ".join(b.lower().split());
}

impl reset_garden {
    for p in [root --> [?:Bed]] {
        for planting in plantings_in(p) {
            del planting;
        }
        del p;
    }
    for plant in [root --> [?:Plant]] {
        del plant;
    }
}

impl seed_garden {
    for (name, water, harvest) in BUILTIN_PLANTS {
        root ++> Plant(name=name, water_every=water, harvest_after=harvest);
    }
    for (first, kind, second) in BUILTIN_PAIRS {
        add_pair(first, kind, second);
    }
}

impl load_garden(path: str = GARDEN_FILE) {
    kept_at = path;
    reset_garden();
    if not os.path.exists(path) {
        seed_garden();
        return;
    }
    try {
        text = "";
        with open(path) as f {
            text = f.read();
        }
        data = json.loads(text);
        plants: dict[str, Plant] = {};
        for item in data["plants"] {
            p = root ++> Plant(
                name=str(item["name"]),
                water_every=int(item["water_every"]),
                harvest_after=int(item["harvest_after"]),
            );
            plants[p.name] = p;
        }
        for item in data["pairs"] {
            a = plants[str(item["first"])];
            b = plants[str(item["second"])];
            if str(item["kind"]) == "helps" {
                a +>:Helps:+> b;
            } else {
                a +>:Harms:+> b;
            }
        }
        for item in data["beds"] {
            bed = root ++> Bed(name=str(item["name"]), size=int(item["size"]));
            for row in item["plantings"] {
                planting = bed +>:Holds:+> Planting(
                    count=int(row["count"]),
                    planted=str(row["planted"]),
                    watered=str(row["watered"]),
                );
                planting +>:Grows:+> plants[str(row["plant"])];
            }
        }
    } except (ValueError, KeyError, TypeError) as e {
        raise Refused(f"{path} could not be read as a garden: {e}");
    }
}

impl save_garden {
    plants: list[dict[str, any]] = [];
    pairs: list[dict[str, any]] = [];
    for p in all_plants() {
        plants.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
        });
        for other in [p ->:Helps:->] {
            pairs.append({"first": p.name, "kind": "helps", "second": other.name});
        }
        for other in [p ->:Harms:->] {
            pairs.append({"first": p.name, "kind": "harms", "second": other.name});
        }
    }
    beds: list[dict[str, any]] = [];
    for bed in all_beds() {
        rows: list[dict[str, any]] = [];
        for planting in plantings_in(bed) {
            rows.append({
                "plant": plant_of(planting).name,
                "count": planting.count,
                "planted": planting.planted,
                "watered": planting.watered,
            });
        }
        beds.append({"name": bed.name, "size": bed.size, "plantings": rows});
    }
    data: dict[str, any] = {"version": 1, "plants": plants, "pairs": pairs, "beds": beds};
    fresh = kept_at + ".tmp";
    with open(fresh, "w") as f {
        f.write(json.dumps(data, indent=2) + "\n");
    }
    os.replace(fresh, kept_at);
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl find_bed(name: str) -> Bed {
    beds = all_beds();
    for bed in beds {
        if same_name(bed.name, name) {
            return bed;
        }
    }
    for bed in beds {
        if same_name(bed.name, "bed " + name) or same_name("bed " + bed.name, name) {
            return bed;
        }
    }
    known = ", ".join([b.name for b in beds]) or "none yet";
    raise WrongName(f"there is no bed called '{name}' (beds: {known})");
}

impl find_plant(name: str) -> Plant {
    plants = all_plants();
    tries = [name];
    low = name.strip().lower();
    if low.endswith("es") {
        tries.append(low[:-2]);
    }
    if low.endswith("s") {
        tries.append(low[:-1]);
    }
    for t in tries {
        for p in plants {
            if same_name(p.name, t) {
                return p;
            }
        }
    }
    raise WrongName(
        f"there is no plant called '{name}' (add it with add-plant, or see the list with plants)"
    );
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

impl used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl helps(a: Plant, b: Plant) -> bool {
    return len([edge a ->:Helps:-> b]) > 0;
}

impl harms(a: Plant, b: Plant) -> bool {
    return len([edge a ->:Harms:-> b]) > 0;
}

impl pairs_of(plant: Plant) -> list[str] {
    lines: list[str] = [];
    for other in [plant ->:Helps:->] {
        lines.append(f"{plant.name} helps {other.name}");
    }
    for other in [plant <-:Helps:<-] {
        lines.append(f"{other.name} helps {plant.name}");
    }
    for other in [plant ->:Harms:->] {
        lines.append(f"{plant.name} harms {other.name}");
    }
    for other in [plant <-:Harms:<-] {
        lines.append(f"{other.name} harms {plant.name}");
    }
    return lines;
}

impl all_pairs -> list[str] {
    lines: list[str] = [];
    for p in all_plants() {
        for other in [p ->:Helps:->] {
            lines.append(f"{p.name} helps {other.name}");
        }
        for other in [p ->:Harms:->] {
            lines.append(f"{p.name} harms {other.name}");
        }
    }
    return lines;
}

impl conflicts(bed: Bed, plant: Plant) -> list[str] {
    found: list[str] = [];
    for planting in plantings_in(bed) {
        other = plant_of(planting);
        if harms(plant, other) {
            line = f"{plant.name} harms {other.name}";
            if line not in found {
                found.append(line);
            }
        }
        if harms(other, plant) {
            line = f"{other.name} harms {plant.name}";
            if line not in found {
                found.append(line);
            }
        }
    }
    return found;
}

impl add_bed(name: str, size: int) -> Bed {
    clean = " ".join(name.split());
    if clean == "" {
        raise BadValue("a bed needs a name");
    }
    if size < 1 {
        raise BadValue("a bed needs room for at least one plant");
    }
    for bed in all_beds() {
        if same_name(bed.name, clean) {
            raise WrongName(f"there is already a bed called '{bed.name}'");
        }
    }
    return root ++> Bed(name=clean, size=size);
}

impl remove_bed(name: str, force: bool = False) -> int {
    bed = find_bed(name);
    held = plantings_in(bed);
    if len(held) > 0 and not force {
        raise Refused(f"{bed.name} still holds {len(held)} planting(s)");
    }
    for planting in held {
        del planting;
    }
    del bed;
    return len(held);
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    clean = " ".join(name.lower().split());
    if clean == "" {
        raise BadValue("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise BadValue("days between watering and days to harvest must be at least 1");
    }
    for p in all_plants() {
        if same_name(p.name, clean) {
            raise WrongName(f"there is already a plant called '{p.name}'");
        }
    }
    return root ++> Plant(name=clean, water_every=water_every, harvest_after=harvest_after);
}

impl add_pair(first: str, kind: str, second: str) -> str {
    if kind not in ["helps", "harms"] {
        raise BadValue(f"'{kind}' should be helps or harms");
    }
    a = find_plant(first);
    b = find_plant(second);
    if a.name == b.name {
        raise BadValue("a plant cannot be paired with itself");
    }
    line = f"{a.name} {kind} {b.name}";
    if kind == "helps" {
        if helps(a, b) {
            return line + " (already known)";
        }
        if harms(a, b) {
            raise Refused(f"{a.name} is already known to harm {b.name}");
        }
        a +>:Helps:+> b;
    } else {
        if harms(a, b) {
            return line + " (already known)";
        }
        if helps(a, b) {
            raise Refused(f"{a.name} is already known to help {b.name}");
        }
        a +>:Harms:+> b;
    }
    return line;
}

impl plant_in(
    bed_name: str, plant_name: str, count: int, day: date, force: bool = False
) -> Planting {
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    if count < 1 {
        raise BadValue("plant at least one");
    }
    free = bed.size - used(bed);
    if count > free {
        raise Refused(f"{bed.name} has room for {free} more, not {count}");
    }
    bad = conflicts(bed, plant);
    if len(bad) > 0 and not force {
        raise Refused(f"in {bed.name}, " + "; ".join(bad));
    }
    when = day.isoformat();
    for planting in plantings_in(bed) {
        if plant_of(planting).name == plant.name and planting.planted == when {
            planting.count += count;
            return planting;
        }
    }
    planting = bed +>:Holds:+> Planting(count=count, planted=when, watered=when);
    planting +>:Grows:+> plant;
    return planting;
}

impl unplant(bed_name: str, plant_name: str, count: int = 0) -> int {
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    mine = [p for p in plantings_in(bed) if plant_of(p).name == plant.name];
    total = sum([p.count for p in mine]);
    if total == 0 {
        raise WrongName(f"there is no {plant.name} in {bed.name}");
    }
    if count < 0 or count > total {
        raise BadValue(f"{bed.name} holds {total} {plant.name}, not {count}");
    }
    left = total if count == 0 else count;
    removed = left;
    for p in reversed(mine) {
        if left == 0 {
            break;
        }
        if p.count <= left {
            left -= p.count;
            del p;
        } else {
            p.count -= left;
            left = 0;
        }
    }
    return removed;
}

impl record_watering(bed_name: str, plant_name: str, day: date) -> int {
    bed = find_bed(bed_name);
    mine = plantings_in(bed);
    if plant_name.strip() != "" {
        plant = find_plant(plant_name);
        mine = [p for p in mine if plant_of(p).name == plant.name];
        if len(mine) == 0 {
            raise WrongName(f"there is no {plant.name} in {bed.name}");
        }
    }
    for p in mine {
        p.watered = day.isoformat();
    }
    return len(mine);
}

impl describe_planting(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} (planted {p.planted}, last watered {p.watered})";
}

impl describe_bed(bed: Bed) -> str {
    head = f"{bed.name}: {used(bed)} of {bed.size} places used";
    rows = [f"  - {describe_planting(p)}" for p in plantings_in(bed)];
    if len(rows) == 0 {
        return head + "\n  (empty)";
    }
    return head + "\n" + "\n".join(rows);
}
