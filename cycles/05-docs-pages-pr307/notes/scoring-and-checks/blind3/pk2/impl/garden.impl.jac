impl today -> date {
    if today_text {
        return date.fromisoformat(today_text);
    }
    return date.today();
}

impl set_today(text: str) {
    date.fromisoformat(text);
    today_text = text;
}

impl clean(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl open_garden(folder: str) {
    garden_file = os.path.join(folder, FILE_NAME);
    for b in [root --> [?:Bed]] {
        root del --> b;
    }
    for p in [root --> [?:Plant]] {
        root del --> p;
    }
    next_id = 1;
    if os.path.exists(garden_file) {
        with open(garden_file) as f {
            load_from(json.loads(f.read()));
        }
    } else {
        seed();
    }
}

impl seed {
    for (name, water, harvest) in BUILT_IN_PLANTS {
        add_plant(name, water, harvest);
    }
    for (a, kind, b) in BUILT_IN_PAIRS {
        add_pair(a, kind, b);
    }
}

impl load_from(data: dict[str, any]) {
    plant_rows: list[dict[str, any]] = data["plants"];
    for row in plant_rows {
        root ++> Plant(
            name=str(row["name"]),
            water_days=int(row["water_days"]),
            harvest_days=int(row["harvest_days"]),
        );
    }
    pair_rows: list[list[str]] = data["pairs"];
    for pair in pair_rows {
        link(find_plant(pair[0]), pair[1], find_plant(pair[2]));
    }
    bed_rows: list[dict[str, any]] = data["beds"];
    for row in bed_rows {
        bed = Bed(name=str(row["name"]), room=int(row["room"]));
        root ++> bed;
        planting_rows: list[dict[str, any]] = row["plantings"];
        for pr in planting_rows {
            p = Planting(
                id=int(pr["id"]),
                count=int(pr["count"]),
                planted=str(pr["planted"]),
                watered=str(pr["watered"]),
            );
            bed +>:Holds:+> p;
            p +>:Of:+> find_plant(str(pr["plant"]));
            next_id = max(next_id, p.id + 1);
        }
    }
}

impl to_data -> dict[str, any] {
    plant_rows: list[dict[str, any]] = [];
    pair_rows: list[list[str]] = [];
    for p in all_plants() {
        plant_rows.append({
            "name": p.name,
            "water_days": p.water_days,
            "harvest_days": p.harvest_days,
        });
        for q in [p ->:Helps:-> [?:Plant]] {
            pair_rows.append([p.name, "helps", q.name]);
        }
        for q in [p ->:Harms:-> [?:Plant]] {
            pair_rows.append([p.name, "harms", q.name]);
        }
    }
    bed_rows: list[dict[str, any]] = [];
    for b in all_beds() {
        planting_rows: list[dict[str, any]] = [];
        for pl in plantings_in(b) {
            planting_rows.append({
                "id": pl.id,
                "plant": plant_of(pl).name,
                "count": pl.count,
                "planted": pl.planted,
                "watered": pl.watered,
            });
        }
        bed_rows.append({"name": b.name, "room": b.room, "plantings": planting_rows});
    }
    return {"plants": plant_rows, "pairs": pair_rows, "beds": bed_rows};
}

impl save {
    if not garden_file {
        return;
    }
    with open(garden_file + ".tmp", "w") as f {
        f.write(json.dumps(to_data(), indent=2) + "\n");
    }
    os.replace(garden_file + ".tmp", garden_file);
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in all_beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:-> [?:Planting]];
}

impl plant_of(planting: Planting) -> Plant {
    return [planting ->:Of:-> [?:Plant]][0];
}

impl bed_of(planting: Planting) -> Bed {
    return [planting <-:Holds:<- [?:Bed]][0];
}

impl used_room(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl find_bed(name: str) -> Bed {
    wanted = clean(name);
    for b in all_beds() {
        if clean(b.name) == wanted {
            return b;
        }
    }
    for b in all_beds() {
        if clean(b.name) == "bed " + wanted or "bed " + clean(b.name) == wanted {
            return b;
        }
    }
    names = ", ".join([b.name for b in all_beds()]) or "none yet";
    raise UnknownName(f"there is no bed called '{name}' (beds: {names})");
}

impl find_plant(name: str) -> Plant {
    wanted = clean(name);
    tries = [wanted];
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        for p in [root --> [?:Plant, name == t]] {
            return p;
        }
    }
    raise UnknownName(f"there is no plant called '{name}' (see: plotkeeper plants)");
}

impl helps(a: Plant, b: Plant) -> bool {
    return len([a ->:Helps:-> [?:Plant, name == b.name]]) > 0;
}

impl harms(a: Plant, b: Plant) -> bool {
    return len([a ->:Harms:-> [?:Plant, name == b.name]]) > 0;
}

impl clashes(a: Plant, b: Plant) -> bool {
    return harms(a, b) or harms(b, a);
}

impl link(a: Plant, kind: str, b: Plant) {
    if kind == "helps" {
        if not helps(a, b) {
            a +>:Helps:+> b;
        }
    } elif kind == "harms" {
        if not harms(a, b) {
            a +>:Harms:+> b;
        }
    } else {
        raise Refused(f"a pair is 'helps' or 'harms', not '{kind}'");
    }
}

impl add_bed(name: str, room: int) -> Bed {
    if not clean(name) {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    for b in all_beds() {
        if clean(b.name) == clean(name) {
            raise Refused(f"there is a bed called '{b.name}' already");
        }
    }
    bed = Bed(name=name.strip(), room=room);
    root ++> bed;
    return bed;
}

impl remove_bed(name: str) -> int {
    bed = find_bed(name);
    gone = sum([p.count for p in plantings_in(bed)]);
    root del --> bed;
    return gone;
}

impl add_plant(name: str, water_days: int, harvest_days: int) -> Plant {
    n = clean(name);
    if not n {
        raise Refused("a plant needs a name");
    }
    if water_days < 1 or harvest_days < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    if len([root --> [?:Plant, name == n]]) > 0 {
        raise Refused(f"there is a plant called '{n}' already");
    }
    p = Plant(name=n, water_days=water_days, harvest_days=harvest_days);
    root ++> p;
    return p;
}

impl add_pair(a: str, kind: str, b: str) {
    first = find_plant(a);
    second = find_plant(b);
    if first.name == second.name {
        raise Refused("a pair needs two different plants");
    }
    link(first, kind, second);
}

impl clashes_in(bed: Bed, plant: Plant) -> list[str] {
    names: list[str] = [];
    for pl in plantings_in(bed) {
        other = plant_of(pl);
        if clashes(plant, other) and other.name not in names {
            names.append(other.name);
        }
    }
    return names;
}

impl sow(bed_name: str, plant_name: str, count: int, on: str, anyway: bool) -> Planting {
    bed = find_bed(bed_name);
    kind = find_plant(plant_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    when = on or today().isoformat();
    date.fromisoformat(when);
    left = bed.room - used_room(bed);
    if count > left {
        raise Refused(f"{bed.name} has room for {left} more, not {count}");
    }
    bad = clashes_in(bed, kind);
    if bad and not anyway {
        raise Harmful(
            f"{kind.name} and {', '.join(bad)} harm each other in {bed.name}; nothing was planted"
        );
    }
    p = Planting(id=next_id, count=count, planted=when, watered=when);
    next_id += 1;
    bed +>:Holds:+> p;
    p +>:Of:+> kind;
    return p;
}

impl uproot(bed_name: str, plant_name: str, count: int) -> int {
    bed = find_bed(bed_name);
    kind = find_plant(plant_name);
    mine = [p for p in plantings_in(bed) if plant_of(p).name == kind.name];
    if not mine {
        raise UnknownName(f"there is no {kind.name} in {bed.name}");
    }
    have = sum([p.count for p in mine]);
    wanted = have if count <= 0 else count;
    if wanted > have {
        raise Refused(f"{bed.name} has {have} {kind.name}, not {wanted}");
    }
    gone = 0;
    for p in sorted(mine, key=lambda (x: Planting) -> int { -x.id }) {
        if gone == wanted {
            break;
        }
        take = min(p.count, wanted - gone);
        p.count -= take;
        gone += take;
        if p.count == 0 {
            bed del --> p;
        }
    }
    return gone;
}

impl water_bed(bed_name: str, plant_name: str) -> int {
    bed = find_bed(bed_name);
    mine = plantings_in(bed);
    if plant_name {
        kind = find_plant(plant_name);
        mine = [p for p in mine if plant_of(p).name == kind.name];
        if not mine {
            raise UnknownName(f"there is no {kind.name} in {bed.name}");
        }
    }
    when = today().isoformat();
    for p in mine {
        p.watered = when;
    }
    return len(mine);
}

impl water_due(p: Planting) -> date {
    return date.fromisoformat(p.watered) + timedelta(days=plant_of(p).water_days);
}

impl harvest_due(p: Planting) -> date {
    return date.fromisoformat(p.planted) + timedelta(days=plant_of(p).harvest_days);
}

impl describe(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} (planted {p.planted})";
}

impl beds_text -> str {
    lines: list[str] = [];
    for b in all_beds() {
        lines.append(f"{b.name}: {used_room(b)} of {b.room} places used");
        for p in plantings_in(b) {
            lines.append(f"  {describe(p)}, last watered {p.watered}");
        }
    }
    return "\n".join(lines) if lines else "No beds yet.";
}

impl plants_text -> str {
    lines = [f"{'plant':<10} water every  harvest after"];
    for p in all_plants() {
        lines.append(f"{p.name:<10} {p.water_days:>3} days     {p.harvest_days:>4} days");
    }
    return "\n".join(lines);
}

impl pairs_text -> str {
    lines: list[str] = [];
    for p in all_plants() {
        for q in [p ->:Helps:-> [?:Plant]] {
            lines.append(f"{p.name} helps {q.name}");
        }
        for q in [p ->:Harms:-> [?:Plant]] {
            lines.append(f"{p.name} harms {q.name}");
        }
    }
    return "\n".join(lines) if lines else "No pairs yet.";
}
