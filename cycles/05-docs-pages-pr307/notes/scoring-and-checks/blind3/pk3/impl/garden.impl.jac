impl new_garden -> Garden {
    g = Garden();
    for (name, water, harvest) in BUILT_IN_PLANTS {
        g ++> Plant(name=name, water_days=water, harvest_days=harvest);
    }
    for (first, relation, second) in BUILT_IN_PAIRS {
        add_pair(g, first, relation, second);
    }
    return g;
}

impl load_garden(path: str) -> Garden {
    if not os.path.exists(path) {
        return new_garden();
    }
    with open(path) as f {
        data: dict[str, any] = json.load(f);
    }
    g = Garden();
    for p in data.get("plants", []) {
        g ++> Plant(
            name=str(p["name"]),
            water_days=int(p["water_days"]),
            harvest_days=int(p["harvest_days"]),
        );
    }
    for pair in data.get("pairs", []) {
        add_pair(g, str(pair["first"]), str(pair["relation"]), str(pair["second"]));
    }
    for b in data.get("beds", []) {
        bed = g ++> Bed(name=str(b["name"]), room=int(b["room"]));
        for pt in b.get("plantings", []) {
            planting = bed +>:Holds:+> Planting(
                count=int(pt["count"]),
                planted=str(pt["planted"]),
                watered=str(pt.get("watered", "")),
            );
            planting +>:Of:+> find_plant(g, str(pt["plant"]));
        }
    }
    return g;
}

impl save_garden(g: Garden, path: str) {
    data = {
        "plants": [
            {"name": p.name, "water_days": p.water_days, "harvest_days": p.harvest_days}
            for p in [g --> [?:Plant]]
        ],
        "pairs": [
            {"first": v.first, "relation": v.relation, "second": v.second}
            for v in list_pairs(g)
        ],
        "beds": [
            {
                "name": b.name,
                "room": b.room,
                "plantings": [
                    {"plant": v.plant, "count": v.count, "planted": v.planted, "watered": v.watered}
                    for v in b.plantings
                ],
            }
            for b in list_beds(g)
        ],
    };
    tmp = path + ".tmp";
    with open(tmp, "w") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(tmp, path);
}

impl clean(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl find_bed(g: Garden, called: str) -> Bed {
    want = clean(called);
    for b in [g --> [?:Bed]] {
        if clean(b.name) == want or clean(b.name) == "bed " + want {
            return b;
        }
    }
    known = ", ".join([b.name for b in [g --> [?:Bed]]]) or "none yet";
    raise WrongName(f"there is no bed called '{called}' (beds: {known})");
}

impl find_plant(g: Garden, called: str) -> Plant {
    want = clean(called);
    tries = [want];
    if want.endswith("es") {
        tries.append(want[:-2]);
    }
    if want.endswith("s") {
        tries.append(want[:-1]);
    }
    for t in tries {
        found = [g --> [?:Plant, name == t]];
        if found {
            return found[0];
        }
    }
    raise WrongName(f"there is no plant called '{called}' (see `plotkeeper plants`)");
}

impl check_date(text: str) -> str {
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise BadValue(f"'{text}' is not a date like 2026-05-01");
    }
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl view(p: Planting) -> PlantingView {
    return PlantingView(
        bed=bed_of(p).name,
        plant=plant_of(p).name,
        count=p.count,
        planted=p.planted,
        watered=p.watered or p.planted,
    );
}

impl used(b: Bed) -> int {
    return sum([p.count for p in [b ->:Holds:->]]);
}

impl list_beds(g: Garden) -> list[BedView] {
    return [
        BedView(
            name=b.name, room=b.room, used=used(b), plantings=[view(p) for p in [b ->:Holds:->]]
        )
        for b in [g --> [?:Bed]]
    ];
}

impl list_plants(g: Garden) -> list[PlantView] {
    return [
        PlantView(name=p.name, water_days=p.water_days, harvest_days=p.harvest_days)
        for p in sorted([g --> [?:Plant]], key=lambda (p: Plant) -> str { p.name })
    ];
}

impl list_pairs(g: Garden) -> list[PairView] {
    out: list[PairView] = [];
    for p in [g --> [?:Plant]] {
        for q in [p ->:Helps:->] {
            out.append(PairView(first=p.name, relation="helps", second=q.name));
        }
        for q in [p ->:Harms:->] {
            out.append(PairView(first=p.name, relation="harms", second=q.name));
        }
    }
    return out;
}

impl add_bed(g: Garden, name: str, room: int) -> BedView {
    if clean(name) == "" {
        raise BadValue("a bed needs a name");
    }
    if room < 1 {
        raise BadValue("a bed needs room for at least one plant");
    }
    if [b for b in [g --> [?:Bed]] if clean(b.name) == clean(name)] {
        raise WrongName(f"there is already a bed called '{name}'");
    }
    b = g ++> Bed(name=name.strip(), room=room);
    return BedView(name=b.name, room=b.room, used=0);
}

impl remove_bed(g: Garden, name: str) -> BedView {
    b = find_bed(g, name);
    gone = BedView(
        name=b.name, room=b.room, used=used(b), plantings=[view(p) for p in [b ->:Holds:->]]
    );
    for p in [b ->:Holds:->] {
        del p;
    }
    del b;
    return gone;
}

impl add_plant(g: Garden, name: str, water_days: int, harvest_days: int) -> PlantView {
    if clean(name) == "" {
        raise BadValue("a plant needs a name");
    }
    if water_days < 1 or harvest_days < 1 {
        raise BadValue("days between watering and days to harvest are at least 1");
    }
    if [g --> [?:Plant, name == clean(name)]] {
        raise WrongName(f"there is already a plant called '{clean(name)}'");
    }
    p = g ++> Plant(name=clean(name), water_days=water_days, harvest_days=harvest_days);
    return PlantView(name=p.name, water_days=p.water_days, harvest_days=p.harvest_days);
}

impl add_pair(g: Garden, first: str, relation: str, second: str) -> PairView {
    a = find_plant(g, first);
    b = find_plant(g, second);
    if a == b {
        raise BadValue("a plant cannot help or harm itself");
    }
    rel = clean(relation);
    if rel == "helps" {
        if b not in [a ->:Helps:->] {
            a +>:Helps:+> b;
        }
    } elif rel == "harms" {
        if b not in [a ->:Harms:->] {
            a +>:Harms:+> b;
        }
    } else {
        raise BadValue(f"'{relation}' is neither 'helps' nor 'harms'");
    }
    return PairView(first=a.name, relation=rel, second=b.name);
}

impl harmed_neighbours(b: Bed, p: Plant) -> list[str] {
    out: list[str] = [];
    for q in sorted(
        {plant_of(x).name: plant_of(x) for x in [b ->:Holds:->]}.values(),
        key=lambda (q: Plant) -> str { q.name },
    ) {
        if q in [p ->:Harms:->] {
            out.append(f"{p.name} harms {q.name}");
        } elif p in [q ->:Harms:->] {
            out.append(f"{q.name} harms {p.name}");
        }
    }
    return out;
}

impl plant(
    g: Garden, bed: str, plant_name: str, count: int, on: str, confirmed: bool = False
) -> PlantingView {
    b = find_bed(g, bed);
    p = find_plant(g, plant_name);
    day = check_date(on);
    if count < 1 {
        raise BadValue("plant at least one");
    }
    left = b.room - used(b);
    if count > left {
        raise Refused(f"{b.name} has room for {left} more, not {count}");
    }
    harm = harmed_neighbours(b, p);
    if harm and not confirmed {
        raise Clash(f"not planted: in {b.name}, " + "; ".join(harm));
    }
    for x in [b ->:Holds:->] {
        if plant_of(x) == p and x.planted == day and (x.watered or x.planted) == day {
            x.count += count;
            return view(x);
        }
    }
    x = b +>:Holds:+> Planting(count=count, planted=day);
    x +>:Of:+> p;
    return view(x);
}

impl unplant(g: Garden, bed: str, plant_name: str, count: int = 0) -> list[PlantingView] {
    b = find_bed(g, bed);
    p = find_plant(g, plant_name);
    mine = sorted(
        [x for x in [b ->:Holds:->] if plant_of(x) == p],
        key=lambda (x: Planting) -> str { x.planted },
    );
    if not mine {
        raise WrongName(f"nothing called {p.name} is planted in {b.name}");
    }
    if count < 0 {
        raise BadValue("remove at least one");
    }
    todo = count if count > 0 else sum([x.count for x in mine]);
    if todo > sum([x.count for x in mine]) {
        raise BadValue(f"{b.name} has only {sum([x.count for x in mine])} {p.name}");
    }
    removed: list[PlantingView] = [];
    for x in mine {
        if todo == 0 {
            break;
        }
        take = min(todo, x.count);
        v = view(x);
        v.count = take;
        removed.append(v);
        todo -= take;
        x.count -= take;
        if x.count == 0 {
            del x;
        }
    }
    return removed;
}

impl mark_watered(g: Garden, bed: str, plant_name: str, on: str) -> list[PlantingView] {
    b = find_bed(g, bed);
    day = check_date(on);
    names: list[Plant] = [];
    if clean(plant_name) in ["", "all", "everything"] {
        names = [plant_of(x) for x in [b ->:Holds:->]];
    } else {
        names = [find_plant(g, plant_name)];
    }
    done: list[PlantingView] = [];
    for x in [b ->:Holds:->] {
        if plant_of(x) in names {
            x.watered = day;
            done.append(view(x));
        }
    }
    if not done {
        raise WrongName(f"nothing called {clean(plant_name)} is planted in {b.name}");
    }
    return done;
}
