impl norm(text: str) -> str {
    return " ".join(text.lower().split());
}

impl set_today(text: str) {
    today_text = text;
}

impl today -> date {
    if today_text {
        return day(today_text);
    }
    return date.today();
}

impl day(text: str) -> date {
    return date.fromisoformat(text.strip());
}

impl open_garden(path: str = "plotkeeper.json") {
    garden_file = path;
    if not os.path.exists(path) {
        seed_garden();
        return;
    }
    with open(path) as f {
        data = json.loads(f.read());
    }
    by_name: dict[str, Plant] = {};
    for item in data["plants"] {
        p = root ++> Plant(
            name=str(item["name"]),
            water_every=int(item["water_every"]),
            harvest_after=int(item["harvest_after"]),
        );
        by_name[p.name] = p;
    }
    for item in data["pairs"] {
        a = by_name[str(item["from"])];
        b = by_name[str(item["to"])];
        if str(item["kind"]) == "harms" {
            a +>:Harms:+> b;
        } else {
            a +>:Helps:+> b;
        }
    }
    for item in data["beds"] {
        bed = root ++> Bed(name=str(item["name"]), room=int(item["room"]));
        for entry_ in item["plantings"] {
            pl = Planting(
                count=int(entry_["count"]),
                planted=str(entry_["planted"]),
                watered=str(entry_["watered"]),
            );
            bed +>:Holds:+> pl;
            pl +>:Grows:+> by_name[str(entry_["plant"])];
        }
    }
}

impl save_garden {
    plant_rows: list[dict[str, any]] = [];
    pair_rows: list[dict[str, any]] = [];
    bed_rows: list[dict[str, any]] = [];
    for p in plants() {
        plant_rows.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
        });
        for q in [p ->:Helps:->] {
            pair_rows.append({"from": p.name, "kind": "helps", "to": q.name});
        }
        for q in [p ->:Harms:->] {
            pair_rows.append({"from": p.name, "kind": "harms", "to": q.name});
        }
    }
    for b in beds() {
        rows: list[dict[str, any]] = [];
        for pl in plantings_in(b) {
            rows.append({
                "plant": plant_of(pl).name,
                "count": pl.count,
                "planted": pl.planted,
                "watered": pl.watered,
            });
        }
        bed_rows.append({"name": b.name, "room": b.room, "plantings": rows});
    }
    data: dict[str, any] = {"plants": plant_rows, "pairs": pair_rows, "beds": bed_rows};
    temp = garden_file + ".tmp";
    with open(temp, "w") as f {
        f.write(json.dumps(data, indent=2) + "\n");
    }
    os.replace(temp, garden_file);
}

impl seed_garden {
    rows: list[tuple[str, int, int]] = [
        ("basil", 2, 60),
        ("bean", 3, 60),
        ("cabbage", 3, 85),
        ("carrot", 3, 70),
        ("corn", 3, 80),
        ("cucumber", 2, 55),
        ("dill", 3, 70),
        ("garlic", 5, 240),
        ("lettuce", 2, 45),
        ("marigold", 4, 50),
        ("onion", 4, 100),
        ("pea", 3, 65),
        ("pepper", 2, 80),
        ("potato", 4, 90),
        ("radish", 2, 28),
        ("spinach", 2, 40),
        ("squash", 3, 60),
        ("tomato", 2, 75),
    ];
    by_name: dict[str, Plant] = {};
    for (name, water, harvest) in rows {
        by_name[name] = root ++> Plant(name=name, water_every=water, harvest_after=harvest);
    }
    good: list[tuple[str, str]] = [
        ("basil", "tomato"),
        ("basil", "pepper"),
        ("marigold", "tomato"),
        ("marigold", "squash"),
        ("garlic", "tomato"),
        ("carrot", "onion"),
        ("onion", "carrot"),
        ("onion", "lettuce"),
        ("bean", "corn"),
        ("corn", "bean"),
        ("corn", "squash"),
        ("bean", "squash"),
        ("squash", "corn"),
        ("dill", "cabbage"),
        ("radish", "cucumber"),
        ("lettuce", "radish"),
        ("pea", "carrot"),
        ("carrot", "pea"),
    ];
    bad: list[tuple[str, str]] = [
        ("onion", "bean"),
        ("onion", "pea"),
        ("garlic", "bean"),
        ("garlic", "pea"),
        ("potato", "tomato"),
        ("tomato", "potato"),
        ("dill", "carrot"),
        ("cabbage", "tomato"),
        ("cucumber", "potato"),
        ("potato", "squash"),
    ];
    for (a, b) in good {
        by_name[a] +>:Helps:+> by_name[b];
    }
    for (a, b) in bad {
        by_name[a] +>:Harms:+> by_name[b];
    }
    save_garden();
}

impl beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name });
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl find_bed(called: str) -> Bed {
    wanted = norm(called);
    tries = [wanted];
    if wanted.isdigit() {
        tries.append("bed " + wanted);
    }
    for t in tries {
        found = [root --> [?:Bed, name == t]];
        if found {
            return found[0];
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise UnknownName(f"there is no bed named '{called}' (beds: {known})");
}

impl find_plant(called: str) -> Plant {
    wanted = norm(called);
    tries = [wanted];
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    for t in tries {
        found = [root --> [?:Plant, name == t]];
        if found {
            return found[0];
        }
    }
    raise UnknownName(f"there is no plant named '{called}' (see `plotkeeper plants`)");
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return sorted(
        [bed ->:Holds:->], key=lambda (p: Planting) -> str { p.planted + " " + plant_of(p).name }
    );
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl plant_of(planting: Planting) -> Plant {
    return [planting ->:Grows:->][0];
}

impl bed_of(planting: Planting) -> Bed {
    return [planting <-:Holds:<-][0];
}

impl used_room(bed: Bed) -> int {
    return sum([p.count for p in [bed ->:Holds:->]]);
}

impl free_room(bed: Bed) -> int {
    return bed.room - used_room(bed);
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl plants_in(bed: Bed) -> list[Plant] {
    found: list[Plant] = [];
    for pl in plantings_in(bed) {
        p = plant_of(pl);
        if p not in found {
            found.append(p);
        }
    }
    return found;
}

impl conflicts(plant: Plant, bed: Bed) -> list[str] {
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

impl add_bed(name: str, room: int) -> Bed {
    called = norm(name);
    if not called {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least 1 plant");
    }
    if [root --> [?:Bed, name == called]] {
        raise Refused(f"there is already a bed named '{called}'");
    }
    bed = root ++> Bed(name=called, room=room);
    save_garden();
    return bed;
}

impl remove_bed(name: str) {
    bed = find_bed(name);
    if [bed ->:Holds:->] {
        raise Refused(f"{bed.name} still has plantings; remove them first");
    }
    del bed;
    save_garden();
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    called = norm(name);
    if not called {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    if [root --> [?:Plant, name == called]] {
        raise Refused(f"there is already a plant named '{called}'");
    }
    p = root ++> Plant(name=called, water_every=water_every, harvest_after=harvest_after);
    save_garden();
    return p;
}

impl add_pair(first: str, kind: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a == b {
        raise Refused("a plant cannot be paired with itself");
    }
    if kind not in ["helps", "harms"] {
        raise Refused(f"a pair is 'helps' or 'harms', not '{kind}'");
    }
    if helps(a, b) or harms(a, b) {
        known = "helps" if helps(a, b) else "harms";
        raise Refused(f"it is already known that {a.name} {known} {b.name}");
    }
    if kind == "helps" {
        a +>:Helps:+> b;
    } else {
        a +>:Harms:+> b;
    }
    save_garden();
    return f"{a.name} {kind} {b.name}";
}

impl remove_pair(first: str, kind: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if kind == "helps" and helps(a, b) {
        a del ->:Helps:-> b;
    } elif kind == "harms" and harms(a, b) {
        a del ->:Harms:-> b;
    } else {
        raise UnknownName(f"there is no pair '{a.name} {kind} {b.name}'");
    }
    save_garden();
    return f"{a.name} {kind} {b.name}";
}

impl plant_in(
    plant_name: str, bed_name: str, count: int = 1, on: str = "", anyway: bool = False
) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    if count < 1 {
        raise Refused("plant at least 1");
    }
    when = (day(on) if on else today()).isoformat();
    room = free_room(bed);
    if count > room {
        raise Refused(
            f"{bed.name} has room for {room} more (of {bed.room}); {count} {plant.name} will not "
            f"fit",
        );
    }
    bad = conflicts(plant, bed);
    if bad and not anyway {
        raise HarmfulNeighbour(
            f"not planted: in {bed.name}, "
                + "; ".join(bad)
                + ". Plant anyway only if the gardener agrees.",
        );
    }
    for pl in plantings_in(bed) {
        if plant_of(pl) == plant and pl.planted == when {
            pl.count += count;
            save_garden();
            return pl;
        }
    }
    pl = Planting(count=count, planted=when, watered=when);
    bed +>:Holds:+> pl;
    pl +>:Grows:+> plant;
    save_garden();
    return pl;
}

impl remove_from(bed_name: str, plant_name: str, count: int = 0) -> int {
    bed = find_bed(bed_name);
    plant = find_plant(plant_name);
    mine = [pl for pl in plantings_in(bed) if plant_of(pl) == plant];
    have = sum([pl.count for pl in mine]);
    if have == 0 {
        raise UnknownName(f"there is no {plant.name} in {bed.name}");
    }
    if count < 0 or count > have {
        raise Refused(f"{bed.name} has {have} {plant.name}; cannot remove {count}");
    }
    left = have if count == 0 else count;
    removed = left;
    for pl in reversed(mine) {
        if left == 0 {
            break;
        }
        if pl.count <= left {
            left -= pl.count;
            del pl;
        } else {
            pl.count -= left;
            left = 0;
        }
    }
    save_garden();
    return removed;
}

impl record_watering(bed_name: str, plant_name: str = "", on: str = "") -> int {
    bed = find_bed(bed_name);
    when = (day(on) if on else today()).isoformat();
    mine = plantings_in(bed);
    if plant_name {
        plant = find_plant(plant_name);
        mine = [pl for pl in mine if plant_of(pl) == plant];
        if not mine {
            raise UnknownName(f"there is no {plant.name} in {bed.name}");
        }
    }
    for pl in mine {
        pl.watered = when;
    }
    save_garden();
    return len(mine);
}

impl describe_planting(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} in {bed_of(p).name}, planted {p.planted}";
}

impl water_due(p: Planting) -> date {
    return day(p.watered) + timedelta(days=plant_of(p).water_every);
}

impl harvest_due(p: Planting) -> date {
    return day(p.planted) + timedelta(days=plant_of(p).harvest_after);
}
