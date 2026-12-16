impl key(text: str) -> str {
    return " ".join(text.lower().split());
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise BadValue(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl today_text -> str {
    return date.today().isoformat();
}

impl beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl find_bed(called: str) -> Bed {
    wanted = key(called);
    for b in beds() {
        have = key(b.name);
        if have == wanted or have == "bed " + wanted or "bed " + have == wanted {
            return b;
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise NotFound(f"there is no bed called '{called}' (beds: {known})");
}

impl plural_of(word: str, wanted: str) -> bool {
    if wanted == word or wanted == word + "s" or wanted == word + "es" {
        return True;
    }
    return word.endswith("y") and wanted == word[:-1] + "ies";
}

impl find_plant(called: str) -> Plant {
    wanted = key(called);
    for p in plants() {
        have = key(p.name);
        if plural_of(have, wanted) or plural_of(wanted, have) {
            return p;
        }
    }
    raise NotFound(f"there is no plant called '{called}' (see `plotkeeper plants`)");
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl plantings_in(b: Bed) -> list[Planting] {
    return [b ->:Holds:->];
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend(plantings_in(b));
    }
    return found;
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

impl describe_planting(p: Planting) -> str {
    text = f"{p.count} {plant_of(p).name} in {bed_of(p).name}, planted {p.planted}";
    if p.watered {
        text += f", last watered {p.watered}";
    }
    return text;
}

impl check_number(value: int, what: str) {
    if value < 1 {
        raise BadValue(f"{what} must be 1 or more, not {value}");
    }
}

impl add_bed(name: str, room: int) -> Bed {
    check_number(room, "a bed's room");
    if not key(name) {
        raise BadValue("a bed needs a name");
    }
    for b in beds() {
        if key(b.name) == key(name) {
            raise Refused(f"there is a bed called '{b.name}' already");
        }
    }
    return root ++> Bed(name=" ".join(name.split()), room=room);
}

impl remove_bed(called: str) -> str {
    b = find_bed(called);
    name = b.name;
    for p in plantings_in(b) {
        del p;
    }
    del b;
    return name;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    check_number(water_every, "days between watering");
    check_number(harvest_after, "days to harvest");
    if not key(name) {
        raise BadValue("a plant needs a name");
    }
    for p in plants() {
        if key(p.name) == key(name) {
            raise Refused(f"there is a plant called '{p.name}' already");
        }
    }
    return root ++> Plant(name=key(name), water_every=water_every, harvest_after=harvest_after);
}

impl add_pair(first: str, how: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a is b {
        raise BadValue(f"a pair needs two different plants, not {a.name} twice");
    }
    if how == "helps" {
        if harms(a, b) {
            raise Refused(f"{a.name} is known to harm {b.name}, so it cannot also help it");
        }
        if not helps(a, b) {
            a +>:Helps:+> b;
        }
    } elif how == "harms" {
        if helps(a, b) {
            raise Refused(f"{a.name} is known to help {b.name}, so it cannot also harm it");
        }
        if not harms(a, b) {
            a +>:Harms:+> b;
        }
    } else {
        raise BadValue(f"a pair is 'helps' or 'harms', not '{how}'");
    }
    return f"{a.name} {how} {b.name}";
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
    return found;
}

impl harmful_neighbours(b: Bed, newcomer: Plant) -> list[str] {
    found: list[str] = [];
    for p in plantings_in(b) {
        there = plant_of(p);
        if harms(newcomer, there) {
            found.append(f"{newcomer.name} harms {there.name}");
        }
        if harms(there, newcomer) {
            found.append(f"{there.name} harms {newcomer.name}");
        }
    }
    return sorted(set(found));
}

impl plant_in(bed: str, plant: str, count: int, on: str, anyway: bool) -> Planting {
    check_number(count, "the number of plants");
    day = parse_day(on).isoformat();
    b = find_bed(bed);
    p = find_plant(plant);
    room_left = b.room - used(b);
    if count > room_left {
        raise Refused(f"{b.name} has room for {room_left} more, not {count}");
    }
    trouble = harmful_neighbours(b, p);
    if trouble and not anyway {
        raise HarmfulNeighbours(f"not planted: in {b.name}, {'; '.join(trouble)}");
    }
    for existing in plantings_in(b) {
        if plant_of(existing) is p and existing.planted == day {
            existing.count += count;
            return existing;
        }
    }
    made = b +>:Holds:+> Planting(count=count, planted=day);
    made +>:Of:+> p;
    return made;
}

impl remove_planting(bed: str, plant: str, count: int) -> int {
    b = find_bed(bed);
    p = find_plant(plant);
    mine = [x for x in plantings_in(b) if plant_of(x) is p];
    if not mine {
        raise NotFound(f"there is no {p.name} in {b.name}");
    }
    if count < 0 {
        raise BadValue(f"the number to remove must be 1 or more, not {count}");
    }
    left = count if count > 0 else sum([x.count for x in mine]);
    taken = 0;
    for x in sorted(mine, key=lambda (q: Planting) -> str { q.planted }, reverse=True) {
        if left == 0 {
            break;
        }
        took = min(left, x.count);
        x.count -= took;
        left -= took;
        taken += took;
        if x.count == 0 {
            del x;
        }
    }
    return taken;
}

impl mark_watered(bed: str, plant: str, on: str) -> list[Planting] {
    day = parse_day(on).isoformat();
    b = find_bed(bed);
    chosen = plantings_in(b);
    if plant {
        p = find_plant(plant);
        chosen = [x for x in chosen if plant_of(x) is p];
        if not chosen {
            raise NotFound(f"there is no {p.name} in {b.name}");
        }
    }
    for x in chosen {
        x.watered = day;
    }
    return chosen;
}

impl seed {
    for (name, water, harvest) in BUILTIN_PLANTS {
        root ++> Plant(name=name, water_every=water, harvest_after=harvest);
    }
    for (a, how, b) in BUILTIN_PAIRS {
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
    for known in plants() {
        del known;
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
    for item in data["plants"] {
        root ++> Plant(
            name=str(item["name"]),
            water_every=int(item["water_every"]),
            harvest_after=int(item["harvest_after"]),
        );
    }
    for item in data["pairs"] {
        add_pair(str(item["first"]), str(item["how"]), str(item["second"]));
    }
    for item in data["beds"] {
        b = root ++> Bed(name=str(item["name"]), room=int(item["room"]));
        for kept in item["plantings"] {
            made = b +>:Holds:+> Planting(
                count=int(kept["count"]), planted=str(kept["planted"]), watered=str(kept["watered"])
            );
            made +>:Of:+> find_plant(str(kept["plant"]));
        }
    }
}

impl save(path: str) {
    data: dict[str, any] = {
        "plants": [
            {"name": p.name, "water_every": p.water_every, "harvest_after": p.harvest_after}
            for p in plants()
        ],
        "pairs": [{"first": a, "how": how, "second": b} for (a, how, b) in pairs()],
        "beds": [
            {
                "name": b.name,
                "room": b.room,
                "plantings": [
                    {
                        "plant": plant_of(p).name,
                        "count": p.count,
                        "planted": p.planted,
                        "watered": p.watered,
                    }
                    for p in plantings_in(b)
                ],
            }
            for b in beds()
        ],
    };
    fresh = path + ".tmp";
    with open(fresh, "w") as f {
        f.write(json.dumps(data, indent=2) + "\n");
    }
    os.replace(fresh, path);
}

impl sample_garden {
    seed();
    add_bed("bed 1", 10);
    add_bed("bed 2", 8);
    add_bed("herbs", 4);
    plant_in("bed 1", "squash", 2, "2026-10-01", False);
    plant_in("bed 1", "corn", 4, "2026-09-01", False);
    plant_in("bed 1", "beans", 3, "2026-10-10", False);
    plant_in("bed 2", "tomato", 3, "2026-12-01", False);
    plant_in("bed 2", "basil", 2, "2026-12-13", False);
    plant_in("herbs", "basil", 1, "2026-12-14", False);
}
