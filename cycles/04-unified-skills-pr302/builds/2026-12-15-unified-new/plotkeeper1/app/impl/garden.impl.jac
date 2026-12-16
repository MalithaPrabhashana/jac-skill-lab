impl tidy(text: str) -> str {
    return " ".join(text.strip().lower().split());
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise BadRequest(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl day_text(day: date) -> str {
    return day.isoformat();
}

impl days_from(start: str, days: int) -> date {
    return parse_day(start) + timedelta(days=days);
}

impl seed_garden {
    for (name, water, harvest) in [
        ("tomato", 2, 75),
        ("basil", 2, 60),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("lettuce", 2, 45),
        ("bean", 3, 60),
        ("pea", 3, 60),
        ("cucumber", 2, 55),
        ("marigold", 4, 50),
        ("potato", 5, 90),
        ("corn", 4, 85),
        ("squash", 3, 60),
        ("cabbage", 3, 80),
        ("dill", 3, 50),
        ("garlic", 5, 240),
        ("pepper", 3, 80),
        ("radish", 2, 25),
        ("fennel", 3, 80),
        ("strawberry", 2, 90),
    ] {
        root ++> Plant(name=name, water_every=water, harvest_after=harvest);
    }
    for (giver, kind, taker) in [
        ("basil", "helps", "tomato"),
        ("basil", "helps", "pepper"),
        ("marigold", "helps", "tomato"),
        ("marigold", "helps", "squash"),
        ("tomato", "helps", "carrot"),
        ("carrot", "helps", "onion"),
        ("onion", "helps", "carrot"),
        ("onion", "helps", "lettuce"),
        ("dill", "helps", "cabbage"),
        ("corn", "helps", "bean"),
        ("bean", "helps", "corn"),
        ("bean", "helps", "squash"),
        ("squash", "helps", "corn"),
        ("radish", "helps", "cucumber"),
        ("lettuce", "helps", "radish"),
        ("garlic", "helps", "strawberry"),
        ("fennel", "harms", "tomato"),
        ("fennel", "harms", "bean"),
        ("onion", "harms", "bean"),
        ("onion", "harms", "pea"),
        ("garlic", "harms", "bean"),
        ("garlic", "harms", "pea"),
        ("potato", "harms", "tomato"),
        ("tomato", "harms", "potato"),
        ("dill", "harms", "carrot"),
        ("cabbage", "harms", "strawberry"),
        ("cucumber", "harms", "potato"),
    ] {
        add_pair(giver, kind, taker);
    }
}

impl clear_garden {
    for p in plantings() {
        del p;
    }
    for b in beds() {
        del b;
    }
    for kind in plants() {
        del kind;
    }
    next_planting = 1;
}

impl load_garden(path: str = "") {
    if path != "" {
        garden_file = path;
    }
    clear_garden();
    if not os.path.exists(garden_file) {
        seed_garden();
        return;
    }
    text = "";
    with open(garden_file) as f {
        text = f.read();
    }
    data: dict[str, any] = {};
    try {
        data = json.loads(text);
    } except ValueError as e {
        raise BadRequest(f"{garden_file} is not a garden Plotkeeper can read: {e}");
    }
    plant_rows: list[dict[str, any]] = data.get("plants", []);
    for row in plant_rows {
        root ++> Plant(
            name=str(row["name"]),
            water_every=int(row["water_every"]),
            harvest_after=int(row["harvest_after"]),
        );
    }
    pair_rows: list[dict[str, any]] = data.get("pairs", []);
    for row in pair_rows {
        add_pair(str(row["giver"]), str(row["kind"]), str(row["taker"]));
    }
    bed_rows: list[dict[str, any]] = data.get("beds", []);
    for row in bed_rows {
        root ++> Bed(name=str(row["name"]), room=int(row["room"]));
    }
    planting_rows: list[dict[str, any]] = data.get("plantings", []);
    for row in planting_rows {
        bed = find_bed(str(row["bed"]));
        plant = find_plant(str(row["plant"]));
        planting = Planting(
            id=int(row["id"]),
            count=int(row["count"]),
            planted=str(row["planted"]),
            watered=str(row["watered"]),
        );
        bed +>:Holds:+> planting;
        planting +>:Grows:+> plant;
    }
    next_planting = int(data.get("next_planting", 1));
    for p in plantings() {
        if p.id >= next_planting {
            next_planting = p.id + 1;
        }
    }
}

impl garden_data -> dict[str, any] {
    plant_rows: list[dict[str, any]] = [];
    for kind in plants() {
        plant_rows.append({
            "name": kind.name,
            "water_every": kind.water_every,
            "harvest_after": kind.harvest_after,
        });
    }
    pair_rows: list[dict[str, any]] = [];
    for pair in pairs() {
        pair_rows.append({"giver": pair.giver, "kind": pair.kind, "taker": pair.taker});
    }
    bed_rows: list[dict[str, any]] = [];
    for b in beds() {
        bed_rows.append({"name": b.name, "room": b.room});
    }
    planting_rows: list[dict[str, any]] = [];
    for p in plantings() {
        planting_rows.append({
            "id": p.id,
            "plant": plant_of(p).name,
            "bed": bed_of(p).name,
            "count": p.count,
            "planted": p.planted,
            "watered": p.watered,
        });
    }
    return {
        "plants": plant_rows,
        "pairs": pair_rows,
        "beds": bed_rows,
        "plantings": planting_rows,
        "next_planting": next_planting,
    };
}

impl save_garden {
    text = json.dumps(garden_data(), indent=2);
    partial = garden_file + ".partial";
    with open(partial, "w") as f {
        f.write(text + "\n");
    }
    os.replace(partial, garden_file);
}

impl beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl plants -> list[Plant] {
    return [root --> [?:Plant]];
}

impl plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend(plantings_in(b));
    }
    return sorted(found, key=lambda (p: Planting) -> int { p.id });
}

impl pairs -> list[Pair] {
    found: list[Pair] = [];
    for p in plants() {
        for other in [p ->:Helps:->] {
            found.append(Pair(giver=p.name, kind="helps", taker=other.name));
        }
        for other in [p ->:Harms:->] {
            found.append(Pair(giver=p.name, kind="harms", taker=other.name));
        }
    }
    return found;
}

impl find_bed(name: str) -> Bed {
    wanted = tidy(name);
    bare = wanted.removeprefix("bed ").strip();
    for b in beds() {
        have = tidy(b.name);
        if have == wanted or have == bare or have.removeprefix("bed ").strip() == bare {
            return b;
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise UnknownName(f"there is no bed called '{name}' (beds: {known})");
}

impl find_plant(name: str) -> Plant {
    wanted = tidy(name);
    tries = [wanted];
    if wanted.endswith("ies") {
        tries.append(wanted[:-3] + "y");
    }
    if wanted.endswith("oes") or wanted.endswith("shes") or wanted.endswith("ches") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        for p in plants() {
            if p.name == t {
                return p;
            }
        }
    }
    known = ", ".join(sorted([p.name for p in plants()])) or "none yet";
    raise UnknownName(f"there is no plant called '{name}' (plants: {known})");
}

impl find_planting(id: int) -> Planting {
    for p in plantings() {
        if p.id == id {
            return p;
        }
    }
    raise UnknownName(f"there is no planting #{id}");
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

impl plant_of(planting: Planting) -> Plant {
    return [planting ->:Grows:->][0];
}

impl bed_of(planting: Planting) -> Bed {
    return [planting <-:Holds:<-][0];
}

impl used_room(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl helps(giver: Plant, taker: Plant) -> bool {
    return taker.name in [p.name for p in [giver ->:Helps:->]];
}

impl harms(giver: Plant, taker: Plant) -> bool {
    return taker.name in [p.name for p in [giver ->:Harms:->]];
}

impl harm_with(plant: Plant, bed: Bed) -> list[str] {
    problems: list[str] = [];
    seen: set[str] = set();
    for p in plantings_in(bed) {
        other = plant_of(p);
        if other.name in seen {
            continue;
        }
        seen.add(other.name);
        if harms(plant, other) {
            problems.append(f"{plant.name} harms the {other.name} in {bed.name}");
        }
        if harms(other, plant) and other.name != plant.name {
            problems.append(f"the {other.name} in {bed.name} harms {plant.name}");
        }
    }
    return problems;
}

impl add_bed(name: str, room: int) -> Bed {
    clean = " ".join(name.strip().split());
    if clean == "" {
        raise BadRequest("a bed needs a name");
    }
    if room < 1 {
        raise BadRequest(f"a bed needs room for at least one plant, not {room}");
    }
    for b in beds() {
        if tidy(b.name) == tidy(clean) {
            raise BadRequest(f"there is a bed called '{b.name}' already");
        }
    }
    bed = root ++> Bed(name=clean, room=room);
    save_garden();
    return bed;
}

impl remove_bed(name: str) -> int {
    bed = find_bed(name);
    gone = plantings_in(bed);
    for p in gone {
        del p;
    }
    del bed;
    save_garden();
    return len(gone);
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    clean = tidy(name);
    if clean == "" {
        raise BadRequest("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise BadRequest("days between watering and days to harvest are at least 1");
    }
    for p in plants() {
        if p.name == clean {
            raise BadRequest(f"Plotkeeper knows {clean} already");
        }
    }
    plant = root ++> Plant(name=clean, water_every=water_every, harvest_after=harvest_after);
    save_garden();
    return plant;
}

impl add_pair(giver: str, kind: str, taker: str) -> Pair {
    how = tidy(kind);
    if how not in ["helps", "harms"] {
        raise BadRequest(f"a pair is 'helps' or 'harms', not '{kind}'");
    }
    a = find_plant(giver);
    b = find_plant(taker);
    if a.name == b.name {
        raise BadRequest("a plant cannot be paired with itself");
    }
    a del ->:Helps:-> b;
    a del ->:Harms:-> b;
    if how == "helps" {
        a +>:Helps:+> b;
    } else {
        a +>:Harms:+> b;
    }
    return Pair(giver=a.name, kind=how, taker=b.name);
}

impl plant_in(plant: str, bed: str, count: int = 1, on: str = "", force: bool = False) -> Planting {
    p = find_plant(plant);
    b = find_bed(bed);
    if count < 1 {
        raise BadRequest(f"plant at least one, not {count}");
    }
    day = on if on != "" else day_text(date.today());
    parse_day(day);
    free = b.room - used_room(b);
    if count > free {
        raise BadRequest(f"{b.name} has room for {free} more, not {count}");
    }
    problems = harm_with(p, b);
    if len(problems) > 0 and not force {
        raise Conflict("; ".join(problems));
    }
    planting = Planting(id=next_planting, count=count, planted=day, watered=day);
    next_planting += 1;
    b +>:Holds:+> planting;
    planting +>:Grows:+> p;
    save_garden();
    return planting;
}

impl unplant(plant: str, bed: str, count: int = 0) -> int {
    p = find_plant(plant);
    b = find_bed(bed);
    held = [x for x in plantings_in(b) if plant_of(x).name == p.name];
    if len(held) == 0 {
        raise UnknownName(f"there is no {p.name} in {b.name}");
    }
    have = sum([x.count for x in held]);
    take = have if count <= 0 else count;
    if take > have {
        raise BadRequest(f"{b.name} has {have} {p.name}, not {take}");
    }
    left = take;
    for x in sorted(held, key=lambda (q: Planting) -> int { -q.id }) {
        if left == 0 {
            break;
        }
        if x.count <= left {
            left -= x.count;
            del x;
        } else {
            x.count -= left;
            left = 0;
        }
    }
    save_garden();
    return take;
}

impl record_watering(bed: str, plant: str = "", on: str = "") -> list[Planting] {
    b = find_bed(bed);
    day = on if on != "" else day_text(date.today());
    parse_day(day);
    chosen = plantings_in(b);
    if plant != "" {
        p = find_plant(plant);
        chosen = [x for x in chosen if plant_of(x).name == p.name];
        if len(chosen) == 0 {
            raise UnknownName(f"there is no {p.name} in {b.name}");
        }
    }
    for x in chosen {
        x.watered = day;
    }
    save_garden();
    return chosen;
}

impl planting_text(planting: Planting) -> str {
    return f"#{planting.id} {planting.count} {plant_of(planting).name} in {bed_of(planting).name}, "
        f"planted {planting.planted}, last watered {planting.watered}";
}

impl beds_text -> str {
    lines: list[str] = [];
    for b in beds() {
        lines.append(f"{b.name}: {used_room(b)} of {b.room} places used");
        for p in plantings_in(b) {
            lines.append(f"  #{p.id} {p.count} {plant_of(p).name}, planted {p.planted}");
        }
    }
    return "\n".join(lines) if len(lines) > 0 else "No beds yet.";
}

impl plants_text -> str {
    lines = [
        f"{p.name}: water every {p.water_every} days, ready {p.harvest_after} days after planting"
        for p in sorted(plants(), key=lambda (q: Plant) -> str { q.name })
    ];
    return "\n".join(lines) if len(lines) > 0 else "No plants yet.";
}

impl pairs_text -> str {
    lines = [f"{p.giver} {p.kind} {p.taker}" for p in pairs()];
    return "\n".join(lines) if len(lines) > 0 else "No pairs yet.";
}

impl plantings_text -> str {
    lines = [planting_text(p) for p in plantings()];
    return "\n".join(lines) if len(lines) > 0 else "Nothing is planted yet.";
}
