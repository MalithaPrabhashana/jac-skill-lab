impl builtin_plants -> list[tuple[str, int, int]] {
    return [
        ("tomato", 2, 75),
        ("basil", 2, 30),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("garlic", 5, 240),
        ("lettuce", 2, 45),
        ("radish", 2, 25),
        ("bean", 3, 60),
        ("pea", 3, 60),
        ("corn", 3, 85),
        ("squash", 3, 60),
        ("cucumber", 2, 55),
        ("potato", 4, 90),
        ("cabbage", 3, 80),
        ("dill", 3, 40),
        ("marigold", 3, 50),
        ("pepper", 3, 70),
    ];
}

impl builtin_pairs -> list[tuple[str, str, str]] {
    return [
        ("basil", "helps", "tomato"),
        ("basil", "helps", "pepper"),
        ("marigold", "helps", "tomato"),
        ("marigold", "helps", "bean"),
        ("tomato", "helps", "carrot"),
        ("onion", "helps", "carrot"),
        ("carrot", "helps", "onion"),
        ("bean", "helps", "corn"),
        ("corn", "helps", "squash"),
        ("squash", "helps", "corn"),
        ("dill", "helps", "cabbage"),
        ("radish", "helps", "lettuce"),
        ("onion", "harms", "bean"),
        ("onion", "harms", "pea"),
        ("garlic", "harms", "bean"),
        ("garlic", "harms", "pea"),
        ("tomato", "harms", "potato"),
        ("potato", "harms", "tomato"),
        ("dill", "harms", "carrot"),
        ("cucumber", "harms", "potato"),
        ("cabbage", "harms", "tomato"),
    ];
}

impl today_iso -> str {
    fixed = os.environ.get("PLOTKEEPER_TODAY", "");
    if fixed {
        return parse_day(fixed).isoformat();
    }
    return date.today().isoformat();
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise Refused(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl day_or_today(text: str) -> str {
    if text.strip() {
        return parse_day(text).isoformat();
    }
    return today_iso();
}

impl clean(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl find_bed(called: str) -> Bed {
    wanted = clean(called);
    found = [root --> [?:Bed]][?name == wanted];
    if found {
        return found[0];
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise NotFound(f"there is no bed called '{called}' (beds: {known})");
}

impl find_plant(called: str) -> Plant {
    wanted = clean(called);
    tries = [wanted];
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        found = [root --> [?:Plant]][?name == t];
        if found {
            return found[0];
        }
    }
    raise NotFound(f"there is no plant called '{called}' (see `plotkeeper plants`)");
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

impl used(b: Bed) -> int {
    return sum([p.count for p in plantings_in(b)]);
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl clashes(newcomer: Plant, b: Bed) -> list[Clash] {
    found: list[Clash] = [];
    seen: set[str] = set();
    for p in plantings_in(b) {
        other = plant_of(p);
        if other.name in seen {
            continue;
        }
        if harms(newcomer, other) {
            found.append(Clash(newcomer.name, other.name, newcomer.name, other.name));
            seen.add(other.name);
        } elif harms(other, newcomer) {
            found.append(Clash(newcomer.name, other.name, other.name, newcomer.name));
            seen.add(other.name);
        }
    }
    return found;
}

impl add_bed(name: str, capacity: int) -> Bed {
    wanted = clean(name);
    if not wanted {
        raise Refused("a bed needs a name");
    }
    if capacity < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    if [root --> [?:Bed]][?name == wanted] {
        raise Refused(f"there is already a bed called '{wanted}'");
    }
    return root ++> Bed(name=wanted, capacity=capacity);
}

impl remove_bed(name: str) -> int {
    b = find_bed(name);
    gone = plantings_in(b);
    for p in gone {
        del p;
    }
    del b;
    return len(gone);
}

impl add_plant(name: str, water_every: int, days_to_harvest: int) -> Plant {
    wanted = clean(name);
    if not wanted {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or days_to_harvest < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    if [root --> [?:Plant]][?name == wanted] {
        raise Refused(f"there is already a plant called '{wanted}'");
    }
    return root ++> Plant(name=wanted, water_every=water_every, days_to_harvest=days_to_harvest);
}

impl add_pair(first: str, relation: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a is b {
        raise Refused("a plant is not paired with itself");
    }
    rel = clean(relation);
    if rel in ["helps", "help"] {
        if helps(a, b) {
            return f"{a.name} already helps {b.name}";
        }
        a +>:Helps:+> b;
        return f"{a.name} helps {b.name}";
    }
    if rel in ["harms", "harm"] {
        if harms(a, b) {
            return f"{a.name} already harms {b.name}";
        }
        a +>:Harms:+> b;
        return f"{a.name} harms {b.name}";
    }
    raise Refused(f"'{relation}' is neither 'helps' nor 'harms'");
}

impl plant_in(
    plant_name: str, bed_name: str, count: int, when: str = "", anyway: bool = False
) -> Planting {
    kind = find_plant(plant_name);
    b = find_bed(bed_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    day = day_or_today(when);
    room = b.capacity - used(b);
    if count > room {
        raise Refused(
            f"bed '{b.name}' has room for {room} more plant(s), not {count} (it holds {b.capacity})"
        );
    }
    bad = clashes(kind, b);
    if bad and not anyway {
        said = "; ".join([f"{c.harmer} harms {c.harmed}" for c in bad]);
        raise Refused(
            f"not planted: in bed '{b.name}', {said}. Plant it anyway only if the gardener says so"
        );
    }
    same = [p for p in plantings_in(b) if plant_of(p) is kind and p.planted == day];
    if same {
        same[0].count += count;
        return same[0];
    }
    p = b +>:Holds:+> Planting(count=count, planted=day, watered=day);
    p +>:Of:+> kind;
    return p;
}

impl unplant(plant_name: str, bed_name: str, count: int = 0) -> int {
    kind = find_plant(plant_name);
    b = find_bed(bed_name);
    here_now = sorted(
        [p for p in plantings_in(b) if plant_of(p) is kind],
        key=lambda (p: Planting) -> str { p.planted },
    );
    if not here_now {
        raise NotFound(f"bed '{b.name}' has no {kind.name}");
    }
    left = count if count > 0 else sum([p.count for p in here_now]);
    taken = 0;
    for p in here_now {
        if left <= 0 {
            break;
        }
        if p.count <= left {
            left -= p.count;
            taken += p.count;
            del p;
        } else {
            p.count -= left;
            taken += left;
            left = 0;
        }
    }
    return taken;
}

impl record_watering(bed_name: str = "", plant_name: str = "", when: str = "") -> int {
    day = day_or_today(when);
    chosen = [find_bed(bed_name)] if bed_name.strip() else beds();
    kind: Plant | None = find_plant(plant_name) if plant_name.strip() else None;
    done = 0;
    for b in chosen {
        for p in plantings_in(b) {
            if kind is None or plant_of(p) is kind {
                p.watered = day;
                done += 1;
            }
        }
    }
    if done == 0 and kind is not None {
        raise NotFound(f"no {kind.name} is planted there");
    }
    return done;
}

impl seed {
    for (name, water, harvest) in builtin_plants() {
        add_plant(name, water, harvest);
    }
    for (a, rel, b) in builtin_pairs() {
        add_pair(a, rel, b);
    }
}

impl clear {
    for p in plantings() {
        del p;
    }
    for b in beds() {
        del b;
    }
    for k in plants() {
        del k;
    }
}

impl load_garden(path: str) {
    clear();
    with open(path) as f {
        data: dict[str, any] = json.load(f);
    }
    for k in data.get("plants", []) {
        root ++> Plant(
            name=str(k["name"]),
            water_every=int(k["water_every"]),
            days_to_harvest=int(k["days_to_harvest"]),
        );
    }
    for pair in data.get("pairs", []) {
        add_pair(str(pair["plant"]), str(pair["relation"]), str(pair["other"]));
    }
    for b in data.get("beds", []) {
        bed = root ++> Bed(name=str(b["name"]), capacity=int(b["capacity"]));
        for p in b.get("plantings", []) {
            planting = bed +>:Holds:+> Planting(
                count=int(p["count"]), planted=str(p["planted"]), watered=str(p["watered"])
            );
            planting +>:Of:+> find_plant(str(p["plant"]));
        }
    }
}

impl save_garden {
    out_plants: list[dict[str, any]] = [];
    out_pairs: list[dict[str, any]] = [];
    for k in plants() {
        out_plants.append({
            "name": k.name,
            "water_every": k.water_every,
            "days_to_harvest": k.days_to_harvest,
        });
        for other in [k ->:Helps:->] {
            out_pairs.append({"plant": k.name, "relation": "helps", "other": other.name});
        }
        for other in [k ->:Harms:->] {
            out_pairs.append({"plant": k.name, "relation": "harms", "other": other.name});
        }
    }
    out_beds: list[dict[str, any]] = [];
    for b in beds() {
        kept: list[dict[str, any]] = [];
        for p in plantings_in(b) {
            kept.append({
                "plant": plant_of(p).name,
                "count": p.count,
                "planted": p.planted,
                "watered": p.watered,
            });
        }
        out_beds.append({"name": b.name, "capacity": b.capacity, "plantings": kept});
    }
    data: dict[str, any] = {"plants": out_plants, "pairs": out_pairs, "beds": out_beds};
    target = garden_path or DATA_FILE;
    partial = target + ".tmp";
    with open(partial, "w") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(partial, target);
}

impl open_garden(path: str = "") {
    garden_path = path or os.path.join(os.getcwd(), DATA_FILE);
    if os.path.exists(garden_path) {
        load_garden(garden_path);
    } else {
        clear();
        seed();
    }
}
