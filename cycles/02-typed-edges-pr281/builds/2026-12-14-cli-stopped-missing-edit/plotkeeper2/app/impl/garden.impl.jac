impl today_iso -> str {
    return date.today().isoformat();
}

impl check_date(text: str) -> str {
    try {
        return date.fromisoformat(text).isoformat();
    } except ValueError {
        raise Refused(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl days_after(day: str, days: int) -> str {
    return (date.fromisoformat(day) + timedelta(days=days)).isoformat();
}

impl name_forms(name: str) -> list[str] {
    n = " ".join(name.lower().split());
    forms = [n];
    if n.endswith("ies") {
        forms.append(n[:-3] + "y");
    }
    if n.endswith("oes") or n.endswith("shes") or n.endswith("ches") {
        forms.append(n[:-2]);
    }
    if n.endswith("s") {
        forms.append(n[:-1]);
    }
    return forms;
}

impl clean_name(name: str) -> str {
    return " ".join(name.lower().split());
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl all_plants -> list[Plant] {
    return [root --> [?:Plant]];
}

impl maybe_bed(name: str) -> Bed | None {
    wanted = clean_name(name);
    for b in all_beds() {
        if b.name == wanted {
            return b;
        }
    }
    if wanted.isdigit() {
        for b in all_beds() {
            if b.name == "bed " + wanted {
                return b;
            }
        }
    }
    return None;
}

impl find_bed(name: str) -> Bed {
    found = maybe_bed(name);
    if found is None {
        known = ", ".join([b.name for b in all_beds()]) or "none yet";
        raise NotFound(f"there is no bed called '{name}' (beds: {known})");
    }
    return found;
}

impl maybe_plant(name: str) -> Plant | None {
    for form in name_forms(name) {
        found = [root --> [?:Plant, name == form]];
        if found {
            return found[0];
        }
    }
    return None;
}

impl find_plant(name: str) -> Plant {
    found = maybe_plant(name);
    if found is None {
        raise NotFound(f"there is no plant called '{name}'; `plotkeeper plants` lists them");
    }
    return found;
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl plantings_in(b: Bed) -> list[Planting] {
    return [b ->:Holds:->];
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in all_beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl used_room(b: Bed) -> int {
    return sum([p.count for p in plantings_in(b)]);
}

impl room_left(b: Bed) -> int {
    return b.size - used_room(b);
}

impl plants_in(b: Bed) -> list[Plant] {
    found: list[Plant] = [];
    for p in plantings_in(b) {
        plant = plant_of(p);
        if plant not in found {
            found.append(plant);
        }
    }
    return found;
}

impl helps(a: Plant, b: Plant) -> bool {
    return len([a ->:Helps:-> b]) > 0;
}

impl harms(a: Plant, b: Plant) -> bool {
    return len([a ->:Harms:-> b]) > 0;
}

impl harm_notes(b: Bed, plant: Plant) -> list[str] {
    notes: list[str] = [];
    for other in plants_in(b) {
        if harms(plant, other) {
            notes.append(f"{plant.name} harms {other.name}");
        }
        if other != plant and harms(other, plant) {
            notes.append(f"{other.name} harms {plant.name}");
        }
    }
    return notes;
}

impl make_bed(name: str, size: int) -> Bed {
    return root ++> Bed(name=name, size=size);
}

impl make_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    return root ++> Plant(name=name, water_every=water_every, harvest_after=harvest_after);
}

impl link(a: Plant, relation: str, b: Plant) {
    if relation == "helps" {
        if not helps(a, b) {
            a +>:Helps:+> b;
        }
    } elif not harms(a, b) {
        a +>:Harms:+> b;
    }
}

impl make_planting(b: Bed, plant: Plant, count: int, planted: str, watered: str) -> Planting {
    p = b +>:Holds:+> Planting(count=count, planted=planted, watered=watered);
    p +>:Of:+> plant;
    return p;
}

impl seed_builtins {
    for (name, water, harvest) in BUILTIN_PLANTS {
        make_plant(name, water, harvest);
    }
    for (a, relation, b) in BUILTIN_PAIRS {
        link(find_plant(a), relation, find_plant(b));
    }
}

impl garden_path -> str {
    return os.path.join(os.getcwd(), GARDEN_FILE);
}

impl load_garden {
    for n in [root -->] {
        del n;
    }
    path = garden_path();
    if not os.path.exists(path) {
        seed_builtins();
        return;
    }
    with open(path) as f {
        data: dict[str, any] = json.load(f);
    }
    for p in data.get("plants", []) {
        make_plant(str(p["name"]), int(p["water_every"]), int(p["harvest_after"]));
    }
    for pair in data.get("pairs", []) {
        link(find_plant(str(pair["plant"])), str(pair["relation"]), find_plant(str(pair["other"])));
    }
    for b in data.get("beds", []) {
        bed = make_bed(str(b["name"]), int(b["size"]));
        for p in b.get("plantings", []) {
            make_planting(
                bed,
                find_plant(str(p["plant"])),
                int(p["count"]),
                str(p["planted"]),
                str(p["watered"]),
            );
        }
    }
}

impl save_garden {
    plants: list[dict[str, any]] = [];
    pairs: list[dict[str, str]] = [];
    for p in all_plants() {
        plants.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
        });
        for other in [p ->:Helps:->] {
            pairs.append({"plant": p.name, "relation": "helps", "other": other.name});
        }
        for other in [p ->:Harms:->] {
            pairs.append({"plant": p.name, "relation": "harms", "other": other.name});
        }
    }
    beds: list[dict[str, any]] = [];
    for b in all_beds() {
        kept: list[dict[str, any]] = [];
        for pl in plantings_in(b) {
            kept.append({
                "plant": plant_of(pl).name,
                "count": pl.count,
                "planted": pl.planted,
                "watered": pl.watered,
            });
        }
        beds.append({"name": b.name, "size": b.size, "plantings": kept});
    }
    data: dict[str, any] = {"beds": beds, "plants": plants, "pairs": pairs};
    path = garden_path();
    with open(path + ".tmp", "w") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(path + ".tmp", path);
}

impl add_bed(name: str, size: int) -> Bed {
    wanted = clean_name(name);
    if not wanted {
        raise Refused("a bed needs a name");
    }
    if size < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    if maybe_bed(wanted) is not None {
        raise Refused(f"there is already a bed called '{wanted}'");
    }
    return make_bed(wanted, size);
}

impl remove_bed(name: str) -> str {
    b = find_bed(name);
    gone = b.name;
    if plantings_in(b) {
        raise Refused(f"{gone} still has plantings; take them out first");
    }
    del b;
    return gone;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    wanted = clean_name(name);
    if not wanted {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    if [root --> [?:Plant, name == wanted]] {
        raise Refused(f"there is already a plant called '{wanted}'");
    }
    return make_plant(wanted, water_every, harvest_after);
}

impl add_pair(first: str, relation: str, second: str) -> str {
    if relation not in ["helps", "harms"] {
        raise Refused(f"'{relation}' is not a relation: say helps or harms");
    }
    a = find_plant(first);
    b = find_plant(second);
    if a == b {
        raise Refused("a plant cannot be paired with itself");
    }
    other = "harms" if relation == "helps" else "helps";
    if (other == "helps" and helps(a, b)) or (other == "harms" and harms(a, b)) {
        raise Refused(f"{a.name} already {other} {b.name}");
    }
    link(a, relation, b);
    return f"{a.name} {relation} {b.name}";
}

impl plant_in(
    bed_name: str, plant_name: str, count: int, on: str = "", anyway: bool = False
) -> Planting {
    b = find_bed(bed_name);
    plant = find_plant(plant_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    day = check_date(on) if on else today_iso();
    left = room_left(b);
    if count > left {
        raise Refused(f"{b.name} has room for {left} more, not {count}");
    }
    notes = harm_notes(b, plant);
    if notes and not anyway {
        raise Conflict(
            f"{'; '.join(notes)} in {b.name}. Plant anyway with --anyway, or choose another bed"
        );
    }
    for p in plantings_in(b) {
        if plant_of(p) == plant and p.planted == day {
            p.count += count;
            return p;
        }
    }
    return make_planting(b, plant, count, day, day);
}

impl unplant(bed_name: str, plant_name: str, count: int = 0) -> int {
    b = find_bed(bed_name);
    plant = find_plant(plant_name);
    mine = [p for p in plantings_in(b) if plant_of(p) == plant];
    if not mine {
        raise NotFound(f"there is no {plant.name} in {b.name}");
    }
    have = sum([p.count for p in mine]);
    take = have if count <= 0 else count;
    if take > have {
        raise Refused(f"{b.name} has only {have} {plant.name}");
    }
    left = take;
    for p in sorted(mine, key=lambda (q: Planting) -> str { q.planted }) {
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
    return take;
}

impl water(bed_name: str, plant_name: str = "", on: str = "") -> list[Planting] {
    b = find_bed(bed_name);
    day = check_date(on) if on else today_iso();
    chosen = plantings_in(b);
    if plant_name {
        plant = find_plant(plant_name);
        chosen = [p for p in chosen if plant_of(p) == plant];
        if not chosen {
            raise NotFound(f"there is no {plant.name} in {b.name}");
        }
    }
    if not chosen {
        raise Refused(f"{b.name} has nothing planted");
    }
    for p in chosen {
        p.watered = day;
    }
    return chosen;
}

impl water_due(p: Planting) -> str {
    return days_after(p.watered, plant_of(p).water_every);
}

impl harvest_on(p: Planting) -> str {
    return days_after(p.planted, plant_of(p).harvest_after);
}

impl describe_planting(p: Planting) -> str {
    plant = plant_of(p);
    return (f"{p.count} {plant.name} in {bed_of(p).name}, planted {p.planted}, watered {p.watered}"
        f" (water by {water_due(p)}, harvest from {harvest_on(p)})");
}

impl describe_bed(b: Bed) -> str {
    head = f"{b.name}: {used_room(b)} of {b.size} places used";
    lines = [head];
    for p in plantings_in(b) {
        lines.append(f"  {p.count} {plant_of(p).name}, planted {p.planted}, watered {p.watered}");
    }
    return "\n".join(lines);
}

impl describe_plant(p: Plant) -> str {
    line = f"{p.name}: water every {p.water_every} days, harvest after {p.harvest_after} days";
    helped = [o.name for o in [p ->:Helps:->]];
    harmed = [o.name for o in [p ->:Harms:->]];
    if helped {
        line += f"; helps {', '.join(helped)}";
    }
    if harmed {
        line += f"; harms {', '.join(harmed)}";
    }
    return line;
}

impl describe_pairs(plant_name: str = "") -> list[str] {
    lines: list[str] = [];
    only: Plant | None = None;
    if plant_name {
        only = find_plant(plant_name);
    }
    for p in all_plants() {
        for other in [p ->:Helps:->] {
            if only is None or only == p or only == other {
                lines.append(f"{p.name} helps {other.name}");
            }
        }
        for other in [p ->:Harms:->] {
            if only is None or only == p or only == other {
                lines.append(f"{p.name} harms {other.name}");
            }
        }
    }
    return lines;
}
