impl clean_name(text: str) -> str {
    return " ".join(text.strip().lower().split());
}

impl use_today(text: str) {
    today_text = text;
}

impl today -> date {
    if today_text {
        return parse_day(today_text);
    }
    env_day = os.environ.get("PLOTKEEPER_TODAY", "");
    if env_day {
        return parse_day(env_day);
    }
    return date.today();
}

impl parse_day(text: str) -> date {
    t = text.strip().lower();
    if t == "today" {
        return date.today() if not today_text else date.fromisoformat(today_text);
    }
    try {
        return date.fromisoformat(t);
    } except ValueError {
        raise ValueError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name });
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend([b ->:Holds:->]);
    }
    return sorted(found, key=lambda (p: Planting) -> int { p.num });
}

impl plantings_in(b: Bed) -> list[Planting] {
    return sorted([b ->:Holds:->], key=lambda (p: Planting) -> int { p.num });
}

impl plantings_of(p: Plant) -> list[Planting] {
    return sorted([p <-:Grows:<-], key=lambda (x: Planting) -> int { x.num });
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Grows:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl find_bed(called: str) -> Bed {
    want = clean_name(called);
    tries = [want];
    if want.startswith("bed ") {
        tries.append(want[4:].strip());
    } else {
        tries.append("bed " + want);
    }
    for t in tries {
        found = [root --> [?:Bed, name == t]];
        if found {
            return found[0];
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise NotFound(f"no bed called '{called}' (beds: {known})");
}

impl find_plant(called: str) -> Plant {
    want = clean_name(called);
    tries = [want];
    if want.endswith("ies") {
        tries.append(want[:-3] + "y");
    }
    if want.endswith("es") {
        tries.append(want[:-2]);
    }
    if want.endswith("s") {
        tries.append(want[:-1]);
    }
    for t in tries {
        found = [root --> [?:Plant, name == t]];
        if found {
            return found[0];
        }
    }
    known = ", ".join([p.name for p in plants()]);
    raise NotFound(f"no plant called '{called}' (plants: {known})");
}

impl find_planting(num: int) -> Planting {
    for p in plantings() {
        if p.num == num {
            return p;
        }
    }
    raise NotFound(f"no planting #{num} (see `plotkeeper plantings`)");
}

impl used(b: Bed) -> int {
    return sum([p.count for p in plantings_in(b)]);
}

impl room(b: Bed) -> int {
    return b.size - used(b);
}

impl plants_in(b: Bed) -> list[Plant] {
    seen: list[Plant] = [];
    for p in plantings_in(b) {
        pl = plant_of(p);
        if pl not in seen {
            seen.append(pl);
        }
    }
    return seen;
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl conflicts(p: Plant, b: Bed) -> list[str] {
    found: list[str] = [];
    for other in plants_in(b) {
        if harms(p, other) {
            found.append(f"{p.name} harms {other.name}");
        }
        if other != p and harms(other, p) {
            found.append(f"{other.name} harms {p.name}");
        }
    }
    return found;
}

impl add_bed(called: str, size: int) -> Bed {
    n = clean_name(called);
    if not n {
        raise ValueError("a bed needs a name");
    }
    if size < 1 {
        raise ValueError("a bed needs room for at least one plant");
    }
    if [root --> [?:Bed, name == n]] {
        raise Refused(f"there is a bed called '{n}' already");
    }
    b = root ++> Bed(name=n, size=size);
    save_garden();
    return b;
}

impl remove_bed(called: str) -> str {
    b = find_bed(called);
    if plantings_in(b) {
        raise Refused(
            f"bed '{b.name}' still has {used(b)} plants in it: remove its plantings first"
        );
    }
    n = b.name;
    del b;
    save_garden();
    return f"Removed bed '{n}'.";
}

impl resize_bed(called: str, size: int) -> Bed {
    b = find_bed(called);
    if size < used(b) {
        raise Refused(f"bed '{b.name}' holds {used(b)} plants already; it can't shrink to {size}");
    }
    b.size = size;
    save_garden();
    return b;
}

impl add_plant(called: str, water_days: int, harvest_days: int) -> Plant {
    n = clean_name(called);
    if not n {
        raise ValueError("a plant needs a name");
    }
    if water_days < 1 or harvest_days < 1 {
        raise ValueError("days between watering and days to harvest are at least 1");
    }
    if [root --> [?:Plant, name == n]] {
        raise Refused(f"there is a plant called '{n}' already");
    }
    p = root ++> Plant(name=n, water_days=water_days, harvest_days=harvest_days);
    save_garden();
    return p;
}

impl add_pair(first: str, relation: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    rel = clean_name(relation);
    if rel not in ["helps", "harms"] {
        raise ValueError(f"'{relation}' is neither 'helps' nor 'harms'");
    }
    if a == b {
        raise Refused("a plant is not paired with itself");
    }
    if rel == "helps" {
        if helps(a, b) {
            raise Refused(f"{a.name} helps {b.name} already");
        }
        if harms(a, b) {
            raise Refused(f"{a.name} is known to harm {b.name}");
        }
        a +>:Helps:+> b;
    } else {
        if harms(a, b) {
            raise Refused(f"{a.name} harms {b.name} already");
        }
        if helps(a, b) {
            raise Refused(f"{a.name} is known to help {b.name}");
        }
        a +>:Harms:+> b;
    }
    save_garden();
    return f"Noted: {a.name} {rel} {b.name}.";
}

impl plant_in(
    plant_name: str, bed_name: str, count: int, on: str = "", force: bool = False
) -> Planting {
    p = find_plant(plant_name);
    b = find_bed(bed_name);
    if count < 1 {
        raise ValueError("plant at least one");
    }
    day = parse_day(on) if on else today();
    free = room(b);
    if count > free {
        raise Refused(
            f"bed '{b.name}' has room for {free} more (it holds {used(b)} of {b.size}); {count} "
            f"{p.name} won't fit",
        );
    }
    bad = conflicts(p, b);
    if bad and not force {
        raise Refused(
            f"in bed '{b.name}': {'; '.join(bad)}. Plant anyway only if you mean to (--force)"
        );
    }
    planting = Planting(num=next_planting, count=count, planted=day.isoformat());
    next_planting += 1;
    b +>:Holds:+> planting;
    planting +>:Grows:+> p;
    save_garden();
    return planting;
}

impl unplant(num: int, count: int = 0) -> str {
    p = find_planting(num);
    if count < 0 {
        raise ValueError("count can't be negative");
    }
    what = describe_planting(p);
    if count == 0 or count >= p.count {
        del p;
        save_garden();
        return f"Removed {what}.";
    }
    p.count -= count;
    save_garden();
    return f"Took {count} out; now {describe_planting(p)}.";
}

impl record_watering(nums: list[int], on: str = "") -> str {
    day = parse_day(on) if on else today();
    picked = [find_planting(n) for n in nums];
    for p in picked {
        p.watered = day.isoformat();
    }
    save_garden();
    return f"Watered {len(picked)} planting(s) on {day.isoformat()}: "
        + ", ".join([f"#{p.num} {plant_of(p).name}" for p in picked])
        + ".";
}

impl describe_planting(p: Planting) -> str {
    return f"#{p.num} {p.count} x {plant_of(p).name} in {bed_of(p).name}, planted {p.planted}";
}

impl bed_lines -> str {
    if not beds() {
        return "No beds yet. Add one with `plotkeeper add-bed NAME SIZE`.";
    }
    lines: list[str] = [];
    for b in beds() {
        what = ", ".join([f"{p.count} {plant_of(p).name}" for p in plantings_in(b)]) or "empty";
        lines.append(f"{b.name}: {used(b)}/{b.size} used ({what})");
    }
    return "\n".join(lines);
}

impl plant_lines -> str {
    lines: list[str] = [];
    for p in plants() {
        lines.append(
            f"{p.name}: water every {p.water_days} day(s), ready {p.harvest_days} days after "
            f"planting",
        );
    }
    return "\n".join(lines);
}

impl pair_lines -> str {
    lines: list[str] = [];
    for a in plants() {
        for b in [a ->:Helps:->] {
            lines.append(f"{a.name} helps {b.name}");
        }
        for b in [a ->:Harms:->] {
            lines.append(f"{a.name} harms {b.name}");
        }
    }
    return "\n".join(lines) if lines else "No pairs known.";
}

impl planting_lines -> str {
    found = plantings();
    if not found {
        return "Nothing is planted yet.";
    }
    lines: list[str] = [];
    for p in found {
        watered = f", last watered {p.watered}" if p.watered else ", not watered since planting";
        lines.append(describe_planting(p) + watered);
    }
    return "\n".join(lines);
}

impl seed_garden {
    for (n, w, h) in BUILTIN_PLANTS {
        root ++> Plant(name=n, water_days=w, harvest_days=h);
    }
    for (a, rel, b) in BUILTIN_PAIRS {
        pa = [root --> [?:Plant, name == a]][0];
        pb = [root --> [?:Plant, name == b]][0];
        if rel == "helps" {
            pa +>:Helps:+> pb;
        } else {
            pa +>:Harms:+> pb;
        }
    }
}

impl open_garden(path: str) {
    garden_path = "";
    if not os.path.exists(path) {
        seed_garden();
        garden_path = path;
        return;
    }
    with open(path) as f {
        data: dict[str, any] = json.load(f);
    }
    for rb in data["beds"] {
        root ++> Bed(name=str(rb["name"]), size=int(rb["size"]));
    }
    for rp in data["plants"] {
        root ++> Plant(
            name=str(rp["name"]),
            water_days=int(rp["water_days"]),
            harvest_days=int(rp["harvest_days"]),
        );
    }
    for pair in data["pairs"] {
        first = find_plant(str(pair["plant"]));
        second = find_plant(str(pair["other"]));
        if str(pair["relation"]) == "helps" {
            first +>:Helps:+> second;
        } else {
            first +>:Harms:+> second;
        }
    }
    for pt in data["plantings"] {
        planting = Planting(
            num=int(pt["id"]),
            count=int(pt["count"]),
            planted=str(pt["planted"]),
            watered=str(pt["watered"]),
        );
        find_bed(str(pt["bed"])) +>:Holds:+> planting;
        planting +>:Grows:+> find_plant(str(pt["plant"]));
    }
    next_planting = int(data["next_id"]);
    garden_path = path;
}

impl garden_data -> dict[str, any] {
    pairs: list[dict[str, str]] = [];
    for a in plants() {
        for b in [a ->:Helps:->] {
            pairs.append({"plant": a.name, "relation": "helps", "other": b.name});
        }
        for b in [a ->:Harms:->] {
            pairs.append({"plant": a.name, "relation": "harms", "other": b.name});
        }
    }
    return {
        "version": 1,
        "next_id": next_planting,
        "beds": [{"name": b.name, "size": b.size} for b in beds()],
        "plants": [
            {"name": p.name, "water_days": p.water_days, "harvest_days": p.harvest_days}
            for p in plants()
        ],
        "pairs": pairs,
        "plantings": [
            {
                "id": p.num,
                "plant": plant_of(p).name,
                "bed": bed_of(p).name,
                "count": p.count,
                "planted": p.planted,
                "watered": p.watered,
            }
            for p in plantings()
        ],
    };
}

impl save_garden {
    if not garden_path {
        return;
    }
    tmp = garden_path + ".tmp";
    with open(tmp, "w") as f {
        json.dump(garden_data(), f, indent=2);
        f.write("\n");
    }
    os.replace(tmp, garden_path);
}
