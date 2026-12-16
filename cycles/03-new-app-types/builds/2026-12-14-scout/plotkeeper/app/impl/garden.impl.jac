impl norm(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl all_plants -> list[Plant] {
    return [root --> [?:Plant]];
}

impl bed_named(name: str) -> Bed | None {
    want = norm(name);
    for b in all_beds() {
        if b.name == want {
            return b;
        }
    }
    return None;
}

impl plant_named(name: str) -> Plant | None {
    want = norm(name);
    for p in all_plants() {
        if p.name == want {
            return p;
        }
    }
    return None;
}

impl find_bed(name: str) -> Bed {
    want = norm(name);
    candidates = [want];
    if want.startswith("bed ") {
        candidates.append(want[4:].strip());
    } else {
        candidates.append("bed " + want);
    }
    for c in candidates {
        b = bed_named(c);
        if b is not None {
            return b;
        }
    }
    known = ", ".join(sorted([b.name for b in all_beds()])) or "none yet";
    raise UnknownName(f"no bed named '{name}' (beds: {known})");
}

impl find_plant(name: str) -> Plant {
    want = norm(name);
    candidates = [want];
    if want.endswith("oes") or want.endswith("shes") or want.endswith("ches") {
        candidates.append(want[:-2]);
    }
    if want.endswith("ies") {
        candidates.append(want[:-3] + "y");
    }
    if want.endswith("s") {
        candidates.append(want[:-1]);
    }
    for c in candidates {
        p = plant_named(c);
        if p is not None {
            return p;
        }
    }
    raise UnknownName(f"no plant named '{name}' (see `plotkeeper plants`)");
}

impl check_name(name: str) -> str {
    n = norm(name);
    if n == "" {
        raise UnknownName("a name cannot be empty");
    }
    return n;
}

impl check_day(text: str) -> str {
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise UnknownName(f"'{text}' is not a date; write it as YYYY-MM-DD");
    }
}

impl days_between(earlier: str, later: str) -> int {
    return (date.fromisoformat(later) - date.fromisoformat(earlier)).days;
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

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in sorted(all_beds(), key=lambda (x: Bed) -> str { x.name }) {
        for p in plantings_in(b) {
            found.append(p);
        }
    }
    return found;
}

impl used(b: Bed) -> int {
    return sum([p.count for p in plantings_in(b)]);
}

impl room_left(b: Bed) -> int {
    return b.capacity - used(b);
}

impl helps(a: Plant, b: Plant) -> bool {
    return any([x.name == b.name for x in [a ->:Helps:->]]);
}

impl harms(a: Plant, b: Plant) -> bool {
    return any([x.name == b.name for x in [a ->:Harms:->]]);
}

impl clashes(plant: Plant, b: Bed) -> list[str] {
    found: list[str] = [];
    for p in plantings_in(b) {
        other = plant_of(p);
        if harms(plant, other) {
            found.append(f"{plant.name} harms {other.name}");
        }
        if harms(other, plant) {
            found.append(f"{other.name} harms {plant.name}");
        }
    }
    return sorted(set(found));
}

impl add_bed(name: str, capacity: int) -> Bed {
    n = check_name(name);
    if bed_named(n) is not None {
        raise UnknownName(f"there is already a bed named '{n}'");
    }
    if capacity < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    return root ++> Bed(name=n, capacity=capacity);
}

impl remove_bed(name: str) -> str {
    b = find_bed(name);
    if len(plantings_in(b)) > 0 {
        raise Refused(f"{b.name} still has plantings; remove them first");
    }
    n = b.name;
    del b;
    return n;
}

impl add_plant(name: str, water_every: int, harvest_days: int) -> Plant {
    n = check_name(name);
    if plant_named(n) is not None {
        raise UnknownName(f"there is already a plant named '{n}'");
    }
    if water_every < 1 or harvest_days < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    return root ++> Plant(name=n, water_every=water_every, harvest_days=harvest_days);
}

impl add_pair(kind: str, first: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a.name == b.name {
        raise Refused("a plant cannot be paired with itself");
    }
    if kind == "helps" {
        if helps(a, b) {
            return f"{a.name} already helps {b.name}";
        }
        if harms(a, b) {
            raise Refused(f"{a.name} is already recorded as harming {b.name}");
        }
        a +>:Helps:+> b;
    } elif kind == "harms" {
        if harms(a, b) {
            return f"{a.name} already harms {b.name}";
        }
        if helps(a, b) {
            raise Refused(f"{a.name} is already recorded as helping {b.name}");
        }
        a +>:Harms:+> b;
    } else {
        raise UnknownName(f"'{kind}' is not a kind of pair; use helps or harms");
    }
    return f"{a.name} {kind} {b.name}";
}

impl sow(name: str, bed: str, count: int, day: str, confirmed: bool = False) -> Planting {
    p = find_plant(name);
    b = find_bed(bed);
    when = check_day(day);
    if count < 1 {
        raise Refused("plant at least one");
    }
    left = room_left(b);
    if count > left {
        raise Refused(f"{b.name} has room for {left} more, not {count}");
    }
    bad = clashes(p, b);
    if len(bad) > 0 and not confirmed {
        raise Clash(
            f"{p.name} would share {b.name} with a plant it does not get on with: " + "; ".join(bad)
        );
    }
    for existing in plantings_in(b) {
        if plant_of(existing).name == p.name and existing.planted == when {
            existing.count += count;
            return existing;
        }
    }
    made = Planting(count=count, planted=when, watered=when);
    b +>:Holds:+> made;
    made +>:Grows:+> p;
    return made;
}

impl unplant(name: str, bed: str, count: int = 0) -> int {
    p = find_plant(name);
    b = find_bed(bed);
    mine = [x for x in plantings_in(b) if plant_of(x).name == p.name];
    if len(mine) == 0 {
        raise UnknownName(f"there is no {p.name} in {b.name}");
    }
    total = sum([x.count for x in mine]);
    take = total if count <= 0 else count;
    if take > total {
        raise Refused(f"{b.name} has only {total} {p.name}");
    }
    removed = take;
    for x in sorted(mine, key=lambda (y: Planting) -> str { y.planted }) {
        if take == 0 {
            break;
        }
        if x.count <= take {
            take -= x.count;
            del x;
        } else {
            x.count -= take;
            take = 0;
        }
    }
    return removed;
}

impl water(bed: str, name: str, day: str) -> int {
    b = find_bed(bed);
    when = check_day(day);
    only = "";
    if name.strip() != "" {
        only = find_plant(name).name;
    }
    done = 0;
    for x in plantings_in(b) {
        if only == "" or plant_of(x).name == only {
            x.watered = when;
            done += 1;
        }
    }
    if done == 0 and only != "" {
        raise UnknownName(f"there is no {only} in {b.name}");
    }
    return done;
}

impl seed {
    for (n, w, h) in BUILTIN_PLANTS {
        root ++> Plant(name=n, water_every=w, harvest_days=h);
    }
    for (a, b) in BUILTIN_HELPS {
        add_pair("helps", a, b);
    }
    for (a, b) in BUILTIN_HARMS {
        add_pair("harms", a, b);
    }
}

impl clear {
    for p in all_plantings() {
        del p;
    }
    for b in all_beds() {
        del b;
    }
    for kind in all_plants() {
        del kind;
    }
}

impl load(path: str) {
    clear();
    if not os.path.exists(path) {
        seed();
        return;
    }
    with open(path) as f {
        data: dict[str, any] = json.load(f);
    }
    for pl in data.get("plants", []) {
        root ++> Plant(
            name=str(pl["name"]),
            water_every=int(pl["water_every"]),
            harvest_days=int(pl["harvest_days"]),
        );
    }
    for pr in data.get("pairs", []) {
        add_pair(str(pr["kind"]), str(pr["plant"]), str(pr["other"]));
    }
    for bd in data.get("beds", []) {
        b = root ++> Bed(name=str(bd["name"]), capacity=int(bd["capacity"]));
        for pt in bd.get("plantings", []) {
            made = Planting(
                count=int(pt["count"]), planted=str(pt["planted"]), watered=str(pt["watered"])
            );
            b +>:Holds:+> made;
            made +>:Grows:+> find_plant(str(pt["plant"]));
        }
    }
}

impl save(path: str) {
    plants: list[dict[str, any]] = [];
    pairs: list[dict[str, any]] = [];
    for p in sorted(all_plants(), key=lambda (x: Plant) -> str { x.name }) {
        plants.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_days": p.harvest_days,
        });
        for o in [p ->:Helps:->] {
            pairs.append({"kind": "helps", "plant": p.name, "other": o.name});
        }
        for o in [p ->:Harms:->] {
            pairs.append({"kind": "harms", "plant": p.name, "other": o.name});
        }
    }
    beds: list[dict[str, any]] = [];
    for b in sorted(all_beds(), key=lambda (x: Bed) -> str { x.name }) {
        rows: list[dict[str, any]] = [];
        for x in plantings_in(b) {
            rows.append({
                "plant": plant_of(x).name,
                "count": x.count,
                "planted": x.planted,
                "watered": x.watered,
            });
        }
        beds.append({"name": b.name, "capacity": b.capacity, "plantings": rows});
    }
    data: dict[str, any] = {"plants": plants, "pairs": pairs, "beds": beds};
    tmp = path + ".tmp";
    with open(tmp, "w") as f {
        f.write(json.dumps(data, indent=2) + "\n");
    }
    os.replace(tmp, path);
}
