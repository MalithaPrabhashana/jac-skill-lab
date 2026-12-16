impl set_today(day: str) {
    if day {
        date.fromisoformat(day);
    }
    today_text = day;
}

impl today -> date {
    if today_text {
        return date.fromisoformat(today_text);
    }
    return date.today();
}

impl key(name: str) -> str {
    return " ".join(name.lower().split());
}

impl beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name });
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in [root --> [?:Bed]] {
        found.extend([b ->:Holds:->]);
    }
    return sorted(found, key=lambda (p: Planting) -> int { p.num });
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Grows:->][0];
}

impl plantings_in(b: Bed) -> list[Planting] {
    return sorted([b ->:Holds:->], key=lambda (p: Planting) -> int { p.num });
}

impl room_left(b: Bed) -> int {
    return b.room - sum([p.count for p in [b ->:Holds:->]]);
}

impl bed_named(name: str) -> Bed | None {
    k = key(name);
    tries = [k, "bed " + k, k.removeprefix("bed ")];
    for t in tries {
        for b in [root --> [?:Bed]] {
            if key(b.name) == t {
                return b;
            }
        }
    }
    return None;
}

impl plant_named(name: str) -> Plant | None {
    k = key(name);
    tries = [k];
    if k.endswith("es") {
        tries.append(k[:-2]);
    }
    if k.endswith("s") {
        tries.append(k[:-1]);
    }
    for t in tries {
        for p in [root --> [?:Plant]] {
            if key(p.name) == t {
                return p;
            }
        }
    }
    return None;
}

impl find_bed(name: str) -> Bed {
    b = bed_named(name);
    if b is None {
        known = ", ".join([x.name for x in beds()]) or "none yet";
        raise UnknownName(f"no bed named '{name}' (beds: {known})");
    }
    return b;
}

impl find_plant(name: str) -> Plant {
    p = plant_named(name);
    if p is None {
        raise UnknownName(f"no plant named '{name}' (see `plotkeeper plants`)");
    }
    return p;
}

impl find_planting(num: int) -> Planting {
    for p in plantings() {
        if p.num == num {
            return p;
        }
    }
    raise UnknownName(f"no planting number {num} (see `plotkeeper plantings`)");
}

impl counter -> Counter {
    found = [root --> [?:Counter]];
    if found {
        return found[0];
    }
    return root ++> Counter();
}

impl add_bed(name: str, room: int) -> Bed {
    clean = " ".join(name.split());
    if not clean {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    for b in [root --> [?:Bed]] {
        if key(b.name) == key(clean) {
            raise Refused(f"there is already a bed named '{b.name}'");
        }
    }
    return root ++> Bed(name=clean, room=room);
}

impl remove_bed(name: str) -> str {
    b = find_bed(name);
    said = f"{b.name} and its {len([b ->:Holds:->])} planting(s)";
    for p in [b ->:Holds:->] {
        del p;
    }
    del b;
    return said;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    clean = key(name);
    if not clean {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    for p in [root --> [?:Plant]] {
        if key(p.name) == clean {
            raise Refused(f"there is already a plant named '{p.name}'");
        }
    }
    return root ++> Plant(name=clean, water_every=water_every, harvest_after=harvest_after);
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl add_pair(first: str, relation: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a.name == b.name {
        raise Refused("a plant cannot help or harm itself");
    }
    if relation == "helps" {
        if harms(a, b) or harms(b, a) {
            raise Refused(f"{a.name} and {b.name} are already listed as harming each other");
        }
        if helps(a, b) {
            raise Refused(f"{a.name} already helps {b.name}");
        }
        a +>:Helps:+> b;
        return f"{a.name} helps {b.name}";
    }
    if relation == "harms" {
        if helps(a, b) or helps(b, a) {
            raise Refused(f"{a.name} and {b.name} are already listed as helping each other");
        }
        if harms(a, b) {
            raise Refused(f"{a.name} already harms {b.name}");
        }
        a +>:Harms:+> b;
        return f"{a.name} harms {b.name}";
    }
    raise Refused(f"the relation is 'helps' or 'harms', not '{relation}'");
}

impl pairs -> list[tuple[str, str, str]] {
    found: list[tuple[str, str, str]] = [];
    for a in plants() {
        for b in [a ->:Helps:->] {
            found.append((a.name, "helps", b.name));
        }
        for b in [a ->:Harms:->] {
            found.append((a.name, "harms", b.name));
        }
    }
    return sorted(found);
}

impl clashes(p: Plant, b: Bed) -> list[str] {
    found: list[str] = [];
    for pl in [b ->:Holds:->] {
        other = plant_of(pl);
        if (harms(p, other) or harms(other, p)) and other.name not in found {
            found.append(other.name);
        }
    }
    return sorted(found);
}

impl put_in(
    bed_name: str, plant_name: str, count: int, on: str = "", force: bool = False
) -> Planting {
    b = find_bed(bed_name);
    p = find_plant(plant_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    day = on or today().isoformat();
    date.fromisoformat(day);
    left = room_left(b);
    if count > left {
        raise Refused(f"{b.name} has room for {left} more, not {count}");
    }
    bad = clashes(p, b);
    if bad and not force {
        raise Refused(
            f"{p.name} and {', '.join(bad)} harm each other, and {b.name} already holds "
            f"{', '.join(bad)}",
        );
    }
    c = counter();
    pl = Planting(num=c.next_num, count=count, planted=day, watered=day);
    c.next_num += 1;
    b +>:Holds:+> pl;
    pl +>:Grows:+> p;
    return pl;
}

impl take_out(num: int) -> str {
    pl = find_planting(num);
    said = f"{pl.count} {plant_of(pl).name} from {bed_of(pl).name}";
    del pl;
    return said;
}

impl water(num: int, on: str = "") -> Planting {
    pl = find_planting(num);
    day = on or today().isoformat();
    date.fromisoformat(day);
    pl.watered = day;
    return pl;
}

impl next_water(pl: Planting) -> date {
    return date.fromisoformat(pl.watered) + timedelta(days=plant_of(pl).water_every);
}

impl harvest_day(pl: Planting) -> date {
    return date.fromisoformat(pl.planted) + timedelta(days=plant_of(pl).harvest_after);
}

impl seed {
    for (name, w, h) in BUILTIN_PLANTS {
        add_plant(name, w, h);
    }
    for (a, b) in BUILTIN_HELPS {
        add_pair(a, "helps", b);
    }
    for (a, b) in BUILTIN_HARMS {
        add_pair(a, "harms", b);
    }
}

impl data_path -> str {
    return os.path.join(os.getcwd(), DATA_FILE);
}

impl clear {
    for pl in plantings() {
        del pl;
    }
    for b in [root --> [?:Bed]] {
        del b;
    }
    for p in [root --> [?:Plant]] {
        del p;
    }
    for c in [root --> [?:Counter]] {
        del c;
    }
}

impl load(path: str = "") {
    clear();
    where = path or data_path();
    if not os.path.exists(where) {
        seed();
        return;
    }
    with open(where) as f {
        data: dict[str, any] = json.load(f);
    }
    counter().next_num = int(data.get("next", 1));
    for p in data.get("plants", []) {
        root ++> Plant(
            name=str(p["name"]),
            water_every=int(p["water_every"]),
            harvest_after=int(p["harvest_after"]),
        );
    }
    for b in data.get("beds", []) {
        root ++> Bed(name=str(b["name"]), room=int(b["room"]));
    }
    for pair in data.get("helps", []) {
        find_plant(str(pair[0])) +>:Helps:+> find_plant(str(pair[1]));
    }
    for pair in data.get("harms", []) {
        find_plant(str(pair[0])) +>:Harms:+> find_plant(str(pair[1]));
    }
    for x in data.get("plantings", []) {
        pl = Planting(
            num=int(x["num"]),
            count=int(x["count"]),
            planted=str(x["planted"]),
            watered=str(x["watered"]),
        );
        find_bed(str(x["bed"])) +>:Holds:+> pl;
        pl +>:Grows:+> find_plant(str(x["plant"]));
    }
}

impl save(path: str = "") {
    where = path or data_path();
    data: dict[str, any] = {
        "next": counter().next_num,
        "plants": [
            {"name": p.name, "water_every": p.water_every, "harvest_after": p.harvest_after}
            for p in plants()
        ],
        "beds": [{"name": b.name, "room": b.room} for b in beds()],
        "helps": [[a, b] for (a, rel, b) in pairs() if rel == "helps"],
        "harms": [[a, b] for (a, rel, b) in pairs() if rel == "harms"],
        "plantings": [
            {
                "num": pl.num,
                "bed": bed_of(pl).name,
                "plant": plant_of(pl).name,
                "count": pl.count,
                "planted": pl.planted,
                "watered": pl.watered,
            }
            for pl in plantings()
        ],
    };
    tmp = where + ".tmp";
    with open(tmp, "w") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(tmp, where);
}
