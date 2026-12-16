impl today -> str {
    return date.today().isoformat();
}

impl check_day(text: str) -> str {
    if text == "" {
        return today();
    }
    try {
        return date.fromisoformat(text).isoformat();
    } except ValueError {
        raise BadDate(f"'{text}' is not a date like 2026-05-01");
    }
}

impl day_after(day: str, days: int) -> str {
    return (date.fromisoformat(day) + timedelta(days=days)).isoformat();
}

impl norm(text: str) -> str {
    return " ".join(text.lower().split());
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
    if wanted.startswith("bed ") {
        tries.append(wanted[4:]);
    } else {
        tries.append("bed " + wanted);
    }
    for t in tries {
        found = [root --> [?:Bed, name == t]];
        if found {
            return found[0];
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise UnknownName(f"there is no bed called '{called}' (beds: {known})");
}

impl find_plant(called: str) -> Plant {
    wanted = norm(called);
    tries = [wanted];
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        found = [root --> [?:Plant, name == t]];
        if found {
            return found[0];
        }
    }
    raise UnknownName(
        f"there is no plant called '{called}' (add it with `plotkeeper add-plant`, or see "
        f"`plotkeeper plants`)",
    );
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return sorted(
        [bed ->:Holds:->], key=lambda (p: Planting) -> str { plant_of(p).name + " " + p.planted }
    );
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl used(bed: Bed) -> int {
    return sum([p.count for p in [bed ->:Holds:->]]);
}

impl free(bed: Bed) -> int {
    return bed.room - used(bed);
}

impl describe(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} in {bed_of(p).name} (planted {p.planted})";
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl clashes_with(plant: Plant, bed: Bed) -> list[str] {
    found: list[str] = [];
    for other in sorted({plant_of(p).name: plant_of(p) for p in [bed ->:Holds:->]}.items()) {
        neighbour = other[1];
        if harms(plant, neighbour) {
            found.append(f"{plant.name} harms {neighbour.name}");
        }
        if neighbour != plant and harms(neighbour, plant) {
            found.append(f"{neighbour.name} harms {plant.name}");
        }
    }
    return found;
}

impl make_bed(called: str, room: int) -> Bed {
    named = norm(called);
    if named == "" {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    if [root --> [?:Bed, name == named]] {
        raise Refused(f"there is already a bed called '{named}'");
    }
    return root ++> Bed(name=named, room=room);
}

impl drop_bed(called: str) -> int {
    bed = find_bed(called);
    held = [bed ->:Holds:->];
    for p in held {
        del p;
    }
    del bed;
    return len(held);
}

impl make_plant(called: str, water_every: int, harvest_days: int) -> Plant {
    named = norm(called);
    if named == "" {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_days < 1 {
        raise Refused("days between watering and days to harvest must each be at least 1");
    }
    if [root --> [?:Plant, name == named]] {
        raise Refused(f"there is already a plant called '{named}'");
    }
    return root ++> Plant(name=named, water_every=water_every, harvest_days=harvest_days);
}

impl relate(first: str, kind: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a == b {
        raise Refused(f"{a.name} cannot {kind} itself");
    }
    how = norm(kind);
    if how in ["help", "helps"] {
        if harms(a, b) {
            raise Refused(f"{a.name} is already said to harm {b.name}");
        }
        if helps(a, b) {
            return f"{a.name} already helps {b.name}";
        }
        a +>:Helps:+> b;
        return f"{a.name} now helps {b.name}";
    }
    if how in ["harm", "harms"] {
        if helps(a, b) {
            raise Refused(f"{a.name} is already said to help {b.name}");
        }
        if harms(a, b) {
            return f"{a.name} already harms {b.name}";
        }
        a +>:Harms:+> b;
        return f"{a.name} now harms {b.name}";
    }
    raise Refused(f"'{kind}' is not 'helps' or 'harms'");
}

impl put(
    plant_name: str, bed_name: str, count: int, on: str = "", anyway: bool = False
) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    day = check_day(on);
    if count < 1 {
        raise Refused("plant at least one");
    }
    room_left = free(bed);
    if count > room_left {
        raise Refused(f"{bed.name} has room for {room_left} more, not {count}");
    }
    clashes = clashes_with(plant, bed);
    if clashes and not anyway {
        raise Harmful(
            f"not planted: in {bed.name}, "
                + "; ".join(clashes)
                + ". Plant it anyway only if the gardener agrees.",
        );
    }
    for p in [bed ->:Holds:->] {
        if plant_of(p) == plant and p.planted == day {
            p.count += count;
            return p;
        }
    }
    planting = bed +>:Holds:+> Planting(count=count, planted=day, watered=day);
    planting +>:Of:+> plant;
    return planting;
}

impl pull(plant_name: str, bed_name: str, count: int = 0) -> int {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    held = [p for p in plantings_in(bed) if plant_of(p) == plant];
    if not held {
        raise UnknownName(f"there is no {plant.name} in {bed.name}");
    }
    if count < 0 {
        raise Refused("remove at least one");
    }
    left = count if count > 0 else sum([p.count for p in held]);
    removed = 0;
    for p in reversed(held) {
        if left == 0 {
            break;
        }
        took = min(left, p.count);
        p.count -= took;
        left -= took;
        removed += took;
        if p.count == 0 {
            del p;
        }
    }
    return removed;
}

impl water_bed(bed_name: str, plant_name: str = "", on: str = "") -> list[Planting] {
    bed = find_bed(bed_name);
    day = check_day(on);
    chosen = plantings_in(bed);
    if plant_name != "" {
        plant = find_plant(plant_name);
        chosen = [p for p in chosen if plant_of(p) == plant];
        if not chosen {
            raise UnknownName(f"there is no {plant.name} in {bed.name}");
        }
    }
    for p in chosen {
        p.watered = day;
    }
    return chosen;
}

impl seed {
    for (called, water_every, harvest_days) in [
        ("tomato", 2, 70),
        ("basil", 2, 30),
        ("marigold", 3, 50),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("garlic", 5, 240),
        ("bean", 3, 60),
        ("corn", 3, 80),
        ("squash", 2, 55),
        ("lettuce", 1, 45),
        ("radish", 2, 25),
        ("cucumber", 1, 55),
        ("dill", 3, 40),
        ("potato", 4, 90),
        ("fennel", 3, 80),
        ("pepper", 2, 75),
        ("nasturtium", 4, 50),
    ] {
        make_plant(called, water_every, harvest_days);
    }
    for (a, kind, b) in [
        ("basil", "helps", "tomato"),
        ("marigold", "helps", "tomato"),
        ("carrot", "helps", "tomato"),
        ("basil", "helps", "pepper"),
        ("bean", "helps", "corn"),
        ("corn", "helps", "bean"),
        ("corn", "helps", "squash"),
        ("squash", "helps", "corn"),
        ("onion", "helps", "carrot"),
        ("radish", "helps", "lettuce"),
        ("dill", "helps", "cucumber"),
        ("nasturtium", "helps", "squash"),
        ("nasturtium", "helps", "cucumber"),
        ("potato", "harms", "tomato"),
        ("tomato", "harms", "potato"),
        ("fennel", "harms", "tomato"),
        ("fennel", "harms", "bean"),
        ("onion", "harms", "bean"),
        ("garlic", "harms", "bean"),
        ("dill", "harms", "carrot"),
        ("cucumber", "harms", "potato"),
    ] {
        relate(a, kind, b);
    }
}

impl snapshot -> dict[str, any] {
    found_plants: list[any] = [];
    found_relations: list[any] = [];
    for p in plants() {
        found_plants.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_days": p.harvest_days,
        });
        for other in sorted([p ->:Helps:->], key=lambda (q: Plant) -> str { q.name }) {
            found_relations.append({"plant": p.name, "kind": "helps", "other": other.name});
        }
        for other in sorted([p ->:Harms:->], key=lambda (q: Plant) -> str { q.name }) {
            found_relations.append({"plant": p.name, "kind": "harms", "other": other.name});
        }
    }
    found_beds: list[any] = [];
    for b in beds() {
        held: list[any] = [];
        for pl in plantings_in(b) {
            held.append({
                "plant": plant_of(pl).name,
                "count": pl.count,
                "planted": pl.planted,
                "watered": pl.watered,
            });
        }
        found_beds.append({"name": b.name, "room": b.room, "plantings": held});
    }
    return {"plants": found_plants, "relations": found_relations, "beds": found_beds};
}

impl restore(data: dict[str, any]) {
    for p in data["plants"] {
        root ++> Plant(
            name=str(p["name"]),
            water_every=int(p["water_every"]),
            harvest_days=int(p["harvest_days"]),
        );
    }
    for r in data["relations"] {
        relate(str(r["plant"]), str(r["kind"]), str(r["other"]));
    }
    for b in data["beds"] {
        bed = root ++> Bed(name=str(b["name"]), room=int(b["room"]));
        for p in b["plantings"] {
            planting = bed +>:Holds:+> Planting(
                count=int(p["count"]), planted=str(p["planted"]), watered=str(p["watered"])
            );
            planting +>:Of:+> find_plant(str(p["plant"]));
        }
    }
}

impl open_garden(path: str = "") {
    if path != "" {
        garden_path = path;
    }
    wipe();
    if os.path.exists(garden_path) {
        with open(garden_path) as f {
            restore(json.load(f));
        }
    } else {
        seed();
    }
}

impl keep {
    held = garden_path + ".new";
    with open(held, "w") as f {
        json.dump(snapshot(), f, indent=2);
        f.write("\n");
    }
    os.replace(held, garden_path);
}

impl wipe {
    for b in beds() {
        for p in [b ->:Holds:->] {
            del p;
        }
        del b;
    }
    for pl in plants() {
        del pl;
    }
}
