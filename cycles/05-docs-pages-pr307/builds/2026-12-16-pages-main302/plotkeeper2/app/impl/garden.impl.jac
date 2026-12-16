impl same_name(a: str, b: str) -> bool {
    x = a.strip().lower();
    y = b.strip().lower();
    return x == y or x == y + "s" or x == y + "es" or y == x + "s" or y == x + "es";
}

impl all_beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name.lower() });
}

impl all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl find_bed(called: str) -> Bed {
    for b in all_beds() {
        if b.name.lower() == called.strip().lower() {
            return b;
        }
    }
    squeezed = called.replace(" ", "").lower();
    for b in all_beds() {
        if b.name.replace(" ", "").lower() == squeezed {
            return b;
        }
    }
    names = ", ".join([b.name for b in all_beds()]) or "none yet";
    raise NoSuchName(f"no bed named '{called}' (beds: {names})");
}

impl find_plant(called: str) -> Plant {
    for p in all_plants() {
        if same_name(p.name, called) {
            return p;
        }
    }
    names = ", ".join([p.name for p in all_plants()]);
    raise NoSuchName(f"no plant named '{called}' (plants: {names})");
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Grows:->][0];
}

impl plantings_in(b: Bed) -> list[Planting] {
    return [b ->:Holds:->];
}

impl plantings_of(p: Plant) -> list[Planting] {
    return [p <-:Grows:<-];
}

impl all_plantings -> list[Planting] {
    out: list[Planting] = [];
    for b in all_beds() {
        out.extend(plantings_in(b));
    }
    return out;
}

impl room_left(b: Bed) -> int {
    return b.room - sum([p.count for p in plantings_in(b)]);
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl all_pairs -> list[Pair] {
    out: list[Pair] = [];
    for p in all_plants() {
        for q in [p ->:Helps:->] {
            out.append(Pair(first=p.name, kind="helps", second=q.name));
        }
        for q in [p ->:Harms:->] {
            out.append(Pair(first=p.name, kind="harms", second=q.name));
        }
    }
    return out;
}

impl clear_garden {
    for b in all_beds() {
        for pl in plantings_in(b) {
            del pl;
        }
        del b;
    }
    for p in all_plants() {
        del p;
    }
}

impl new_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    return root ++> Plant(name=name, water_every=water_every, harvest_after=harvest_after);
}

impl link(first: Plant, kind: str, second: Plant) {
    if kind == "helps" {
        first +>:Helps:+> second;
    } else {
        first +>:Harms:+> second;
    }
}

impl seed_garden {
    clear_garden();
    for (name, water_every, harvest_after) in BUILTIN_PLANTS {
        new_plant(name, water_every, harvest_after);
    }
    for (first, kind, second) in BUILTIN_PAIRS {
        link(find_plant(first), kind, find_plant(second));
    }
}

impl open_garden(path: str) {
    garden_path = path;
    if not os.path.exists(path) {
        seed_garden();
        return;
    }
    clear_garden();
    with open(path) as f {
        data: dict[str, any] = json.loads(f.read());
    }
    for p in data["plants"] {
        new_plant(str(p["name"]), int(p["water_every"]), int(p["harvest_after"]));
    }
    for pr in data["pairs"] {
        link(find_plant(str(pr["first"])), str(pr["kind"]), find_plant(str(pr["second"])));
    }
    for b in data["beds"] {
        bed = root ++> Bed(name=str(b["name"]), room=int(b["room"]));
        for pl in b["plantings"] {
            planting = bed +>:Holds:+> Planting(
                count=int(pl["count"]), planted=str(pl["planted"]), watered=str(pl["watered"])
            );
            planting +>:Grows:+> find_plant(str(pl["plant"]));
        }
    }
}

impl save_garden {
    data: dict[str, any] = {
        "plants": [
            {"name": p.name, "water_every": p.water_every, "harvest_after": p.harvest_after}
            for p in all_plants()
        ],
        "pairs": [{"first": pr.first, "kind": pr.kind, "second": pr.second} for pr in all_pairs()],
        "beds": [
            {
                "name": b.name,
                "room": b.room,
                "plantings": [
                    {
                        "plant": plant_of(pl).name,
                        "count": pl.count,
                        "planted": pl.planted,
                        "watered": pl.watered,
                    }
                    for pl in plantings_in(b)
                ],
            }
            for b in all_beds()
        ],
    };
    tmp = garden_path + ".tmp";
    with open(tmp, "w") as f {
        f.write(json.dumps(data, indent=2) + "\n");
    }
    os.replace(tmp, garden_path);
}

impl check_date(text: str) -> str {
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise Refused(f"'{text}' is not a date like 2026-05-01");
    }
}

impl add_bed(name: str, room: int) -> Bed {
    if name.strip() == "" {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    for b in all_beds() {
        if b.name.lower() == name.strip().lower() {
            raise Refused(f"there is a bed named '{b.name}' already");
        }
    }
    return root ++> Bed(name=name.strip(), room=room);
}

impl remove_bed(name: str) -> str {
    b = find_bed(name);
    if plantings_in(b) {
        raise Refused(f"{b.name} still has plantings: take them out first");
    }
    gone = b.name;
    del b;
    return gone;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    if name.strip() == "" {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    for p in all_plants() {
        if p.name == name.strip().lower() {
            raise Refused(f"there is a plant named '{p.name}' already");
        }
    }
    return new_plant(name.strip().lower(), water_every, harvest_after);
}

impl add_pair(first: str, kind: str, second: str) -> Pair {
    if kind != "helps" and kind != "harms" {
        raise Refused(f"a pair is 'helps' or 'harms', not '{kind}'");
    }
    a = find_plant(first);
    b = find_plant(second);
    if a == b {
        raise Refused("a plant is not paired with itself");
    }
    if helps(a, b) or harms(a, b) {
        raise Refused(f"{a.name} already {'helps' if helps(a, b) else 'harms'} {b.name}");
    }
    link(a, kind, b);
    return Pair(first=a.name, kind=kind, second=b.name);
}

impl conflicts(plant: Plant, bed: Bed) -> list[str] {
    out: list[str] = [];
    seen: set[str] = set();
    for p in plantings_in(bed) {
        other = plant_of(p);
        if other.name in seen {
            continue;
        }
        if harms(plant, other) {
            out.append(f"{plant.name} harms the {other.name} in {bed.name}");
            seen.add(other.name);
        } elif harms(other, plant) {
            out.append(f"the {other.name} in {bed.name} harms {plant.name}");
            seen.add(other.name);
        }
    }
    return out;
}

impl plant_in(
    plant_name: str, bed_name: str, count: int, on: str, anyway: bool = False
) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    day = check_date(on);
    left = room_left(bed);
    if count > left {
        raise Refused(f"{bed.name} has room for {left} more, not {count}");
    }
    harm = conflicts(plant, bed);
    if harm and not anyway {
        raise Refused("; ".join(harm) + ": plant anyway to go ahead");
    }
    planting = bed +>:Holds:+> Planting(count=count, planted=day, watered=day);
    planting +>:Grows:+> plant;
    return planting;
}

impl unplant(plant_name: str, bed_name: str, count: int = 0) -> int {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    here_now = [p for p in plantings_in(bed) if plant_of(p) == plant];
    if not here_now {
        raise NoSuchName(f"{bed.name} has no {plant.name}");
    }
    total = sum([p.count for p in here_now]);
    take = total if count <= 0 else count;
    if take > total {
        raise Refused(f"{bed.name} has {total} {plant.name}, not {take}");
    }
    left = take;
    for p in sorted(here_now, key=lambda (x: Planting) -> str { x.planted }) {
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

impl water(bed_name: str, plant_name: str, on: str) -> int {
    bed = find_bed(bed_name);
    day = check_date(on);
    chosen = plantings_in(bed);
    if plant_name.strip() != "" {
        plant = find_plant(plant_name);
        chosen = [p for p in chosen if plant_of(p) == plant];
        if not chosen {
            raise NoSuchName(f"{bed.name} has no {plant.name}");
        }
    }
    for p in chosen {
        p.watered = day;
    }
    return len(chosen);
}
