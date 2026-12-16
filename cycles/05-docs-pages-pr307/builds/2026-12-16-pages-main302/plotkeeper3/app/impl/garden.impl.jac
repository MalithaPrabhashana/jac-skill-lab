impl clean(text: str) -> str {
    return " ".join(text.lower().split());
}

impl iso(text: str) -> str {
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise Refused(f"'{text}' is not a date like 2026-05-01");
    }
}

impl beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name });
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl find_bed(called: str) -> Bed {
    want = clean(called);
    tries = [want, "bed " + want, want.removeprefix("bed ").strip()];
    for t in tries {
        found = [root --> [?:Bed]][?:Bed, name == t];
        if found {
            return found[0];
        }
    }
    names = ", ".join([b.name for b in beds()]) or "none yet";
    raise UnknownName(f"no bed called '{called}' (beds: {names})");
}

impl find_plant(called: str) -> Plant {
    want = clean(called);
    tries = [want];
    if want.endswith("oes") or want.endswith("shes") or want.endswith("ches") {
        tries.append(want[:-2]);
    }
    if want.endswith("ies") {
        tries.append(want[:-3] + "y");
    }
    if want.endswith("s") {
        tries.append(want[:-1]);
    }
    for t in tries {
        found = [root --> [?:Plant]][?:Plant, name == t];
        if found {
            return found[0];
        }
    }
    names = ", ".join([p.name for p in plants()]);
    raise UnknownName(f"no plant called '{called}' (plants: {names})");
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

impl kind_of(planting: Planting) -> Plant {
    return [planting ->:Of:->][0];
}

impl bed_of(planting: Planting) -> Bed {
    return [planting <-:Holds:<-][0];
}

impl plantings_of(plant: Plant) -> list[Planting] {
    return [plant <-:Of:<-];
}

impl used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl helps(plant: Plant) -> list[Plant] {
    return [plant ->:Helps:->];
}

impl helped_by(plant: Plant) -> list[Plant] {
    return [plant <-:Helps:<-];
}

impl enemies(plant: Plant) -> list[Plant] {
    found: list[Plant] = [];
    for other in [plant ->:Harms:->] + [plant <-:Harms:<-] {
        if other not in found {
            found.append(other);
        }
    }
    return sorted(found, key=lambda (p: Plant) -> str { p.name });
}

impl conflicts(plant: Plant, bed: Bed) -> list[str] {
    bad = enemies(plant);
    names: list[str] = [];
    for p in plantings_in(bed) {
        k = kind_of(p);
        if k in bad and k.name not in names {
            names.append(k.name);
        }
    }
    return names;
}

impl add_bed(name: str, room: int) -> Bed {
    n = clean(name);
    if not n {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    if [root --> [?:Bed]][?:Bed, name == n] {
        raise Refused(f"there is a bed called '{n}' already");
    }
    return root ++> Bed(name=n, room=room);
}

impl remove_bed(called: str) -> str {
    bed = find_bed(called);
    name = bed.name;
    for p in plantings_in(bed) {
        del p;
    }
    del bed;
    return name;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    n = clean(name);
    if not n {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    if [root --> [?:Plant]][?:Plant, name == n] {
        raise Refused(f"there is a plant called '{n}' already");
    }
    return root ++> Plant(name=n, water_every=water_every, harvest_after=harvest_after);
}

impl add_pair(first: str, how: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a == b {
        raise Refused("a plant is not paired with itself");
    }
    if how == "helps" {
        if b in helps(a) {
            raise Refused(f"{a.name} helps {b.name} already");
        }
        if b in enemies(a) {
            raise Refused(f"{a.name} and {b.name} are marked as harming each other");
        }
        a +>:Helps:+> b;
    } elif how == "harms" {
        if b in enemies(a) {
            raise Refused(f"{a.name} and {b.name} harm each other already");
        }
        if b in helps(a) or a in helps(b) {
            raise Refused(f"{a.name} and {b.name} are marked as helping each other");
        }
        a +>:Harms:+> b;
    } else {
        raise Refused(f"a pair is 'helps' or 'harms', not '{how}'");
    }
    return f"{a.name} {how} {b.name}";
}

impl put(plant_name: str, bed_name: str, count: int, on: str, force: bool) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    day = iso(on);
    if count < 1 {
        raise Refused("plant at least one");
    }
    left = bed.room - used(bed);
    if count > left {
        raise Refused(f"{bed.name} has room for {left} more, not {count}");
    }
    bad = conflicts(plant, bed);
    if bad and not force {
        raise Refused(
            f"{plant.name} and {', '.join(bad)} harm each other, and {bed.name} has "
            f"{', '.join(bad)}: plant anyway only if you are sure",
        );
    }
    for p in plantings_in(bed) {
        if kind_of(p) == plant and p.planted == day {
            p.count += count;
            return p;
        }
    }
    planting = bed +>:Holds:+> Planting(count=count, planted=day, watered=day);
    planting +>:Of:+> plant;
    return planting;
}

impl take_out(plant_name: str, bed_name: str, count: int | None) -> int {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    mine = [p for p in plantings_in(bed) if kind_of(p) == plant];
    if not mine {
        raise UnknownName(f"{bed.name} has no {plant.name}");
    }
    mine.sort(key=lambda (p: Planting) -> str { p.planted }, reverse=True);
    want = count if count is not None else sum([p.count for p in mine]);
    if want < 1 {
        raise Refused("take out at least one");
    }
    removed = 0;
    for p in mine {
        if removed >= want {
            break;
        }
        take = min(p.count, want - removed);
        p.count -= take;
        removed += take;
        if p.count == 0 {
            del p;
        }
    }
    return removed;
}

impl record_watering(bed_name: str, plant_name: str, on: str) -> int {
    bed = find_bed(bed_name);
    day = iso(on);
    chosen = plantings_in(bed);
    if plant_name {
        plant = find_plant(plant_name);
        chosen = [p for p in chosen if kind_of(p) == plant];
        if not chosen {
            raise UnknownName(f"{bed.name} has no {plant.name}");
        }
    }
    for p in chosen {
        p.watered = day;
    }
    return len(chosen);
}

impl seed {
    for (name, water, harvest) in [
        ("tomato", 2, 75),
        ("basil", 2, 30),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("garlic", 5, 240),
        ("lettuce", 2, 45),
        ("cucumber", 2, 60),
        ("bean", 3, 60),
        ("pea", 3, 65),
        ("corn", 4, 90),
        ("squash", 3, 55),
        ("potato", 4, 90),
        ("cabbage", 3, 80),
        ("marigold", 4, 50),
        ("dill", 3, 40),
        ("fennel", 4, 90),
        ("radish", 2, 25),
        ("asparagus", 5, 730),
    ] {
        root ++> Plant(name=name, water_every=water, harvest_after=harvest);
    }
    for (a, how, b) in [
        ("basil", "helps", "tomato"),
        ("marigold", "helps", "tomato"),
        ("tomato", "helps", "asparagus"),
        ("asparagus", "helps", "tomato"),
        ("carrot", "helps", "onion"),
        ("onion", "helps", "carrot"),
        ("bean", "helps", "corn"),
        ("corn", "helps", "bean"),
        ("corn", "helps", "squash"),
        ("squash", "helps", "corn"),
        ("dill", "helps", "cabbage"),
        ("radish", "helps", "lettuce"),
        ("garlic", "helps", "lettuce"),
        ("marigold", "helps", "bean"),
        ("tomato", "harms", "potato"),
        ("tomato", "harms", "fennel"),
        ("onion", "harms", "bean"),
        ("garlic", "harms", "pea"),
        ("onion", "harms", "pea"),
        ("dill", "harms", "carrot"),
        ("cucumber", "harms", "potato"),
        ("fennel", "harms", "bean"),
        ("cabbage", "harms", "tomato"),
    ] {
        add_pair(a, how, b);
    }
}

impl clear {
    for b in beds() {
        for p in plantings_in(b) {
            del p;
        }
        del b;
    }
    for kind in plants() {
        del kind;
    }
}
