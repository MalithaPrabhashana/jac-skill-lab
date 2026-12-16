impl norm(name: str) -> str {
    return " ".join(name.lower().split());
}

impl today -> str {
    fixed = os.environ.get("PLOTKEEPER_TODAY", "");
    if fixed {
        return check_day(fixed);
    }
    return date.today().isoformat();
}

impl check_day(text: str) -> str {
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise Refused(f"'{text}' is not a date; write it as YYYY-MM-DD");
    }
}

impl beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { norm(b.name) });
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return sorted([bed ->:Holds:->], key=lambda (p: Planting) -> int { p.id });
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for bed in beds() {
        found.extend(plantings_in(bed));
    }
    return found;
}

impl plant_of(planting: Planting) -> Plant {
    return [planting ->:Of:->][0];
}

impl bed_of(planting: Planting) -> Bed {
    return [planting <-:Holds:<-][0];
}

impl used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl find_bed(name: str) -> Bed {
    wanted = norm(name);
    tries = [wanted];
    if wanted.startswith("bed ") {
        tries.append(wanted[4:].strip());
    } else {
        tries.append("bed " + wanted);
    }
    for t in tries {
        for bed in beds() {
            if norm(bed.name) == t {
                return bed;
            }
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise NotFound(f"there is no bed called '{name}' (beds: {known})");
}

impl plant_forms(name: str) -> list[str] {
    wanted = norm(name);
    forms = [wanted];
    if wanted.endswith("oes") or wanted.endswith("ches") or wanted.endswith("shes") {
        forms.append(wanted[:-2]);
    }
    if wanted.endswith("ies") {
        forms.append(wanted[:-3] + "y");
    }
    if wanted.endswith("s") {
        forms.append(wanted[:-1]);
    } else {
        forms.append(wanted + "s");
    }
    return forms;
}

impl find_plant(name: str) -> Plant {
    for form in plant_forms(name) {
        for p in [root --> [?:Plant]] {
            if norm(p.name) == form {
                return p;
            }
        }
    }
    raise NotFound(f"there is no plant called '{name}' (see the list of plants)");
}

impl has_bed(name: str) -> bool {
    try {
        find_bed(name);
        return True;
    } except NotFound {
        return False;
    }
}

impl has_plant(name: str) -> bool {
    try {
        find_plant(name);
        return True;
    } except NotFound {
        return False;
    }
}

impl add_bed(name: str, room: int) -> Bed {
    if not name.strip() {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    if has_bed(name) {
        raise Refused(f"there is already a bed called '{find_bed(name).name}'");
    }
    return root ++> Bed(name=name.strip(), room=room);
}

impl remove_bed(name: str) -> Bed {
    bed = find_bed(name);
    if len(plantings_in(bed)) > 0 {
        raise Refused(f"bed '{bed.name}' still has plants in it; remove them first");
    }
    gone = Bed(name=bed.name, room=bed.room);
    del bed;
    return gone;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    if not name.strip() {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    for p in [root --> [?:Plant]] {
        if norm(p.name) == norm(name) {
            raise Refused(f"there is already a plant called '{p.name}'");
        }
    }
    return root ++> Plant(name=norm(name), water_every=water_every, harvest_after=harvest_after);
}

impl helps(a: Plant, b: Plant) -> bool {
    return len([edge a ->:Helps:-> b]) > 0;
}

impl harms(a: Plant, b: Plant) -> bool {
    return len([edge a ->:Harms:-> b]) > 0;
}

impl relate(a_name: str, kind: str, b_name: str) -> Pair {
    a = find_plant(a_name);
    b = find_plant(b_name);
    how = norm(kind);
    if a.name == b.name {
        raise Refused("a plant cannot help or harm itself");
    }
    if how in ["help", "helps"] {
        if helps(a, b) {
            raise Refused(f"{a.name} already helps {b.name}");
        }
        if harms(a, b) {
            raise Refused(f"{a.name} is already listed as harming {b.name}");
        }
        a +>:Helps:+> b;
        return Pair(a=a.name, kind="helps", b=b.name);
    }
    if how in ["harm", "harms"] {
        if harms(a, b) {
            raise Refused(f"{a.name} already harms {b.name}");
        }
        if helps(a, b) {
            raise Refused(f"{a.name} is already listed as helping {b.name}");
        }
        a +>:Harms:+> b;
        return Pair(a=a.name, kind="harms", b=b.name);
    }
    raise Refused(f"'{kind}' is neither 'helps' nor 'harms'");
}

impl pairs -> list[Pair] {
    found: list[Pair] = [];
    for a in plants() {
        for b in sorted([a ->:Helps:->], key=lambda (p: Plant) -> str { p.name }) {
            found.append(Pair(a=a.name, kind="helps", b=b.name));
        }
        for b in sorted([a ->:Harms:->], key=lambda (p: Plant) -> str { p.name }) {
            found.append(Pair(a=a.name, kind="harms", b=b.name));
        }
    }
    return found;
}

impl conflicts(plant: Plant, bed: Bed) -> list[str] {
    found: list[str] = [];
    for p in plantings_in(bed) {
        other = plant_of(p);
        if (harms(plant, other) or harms(other, plant)) and other.name not in found {
            found.append(other.name);
        }
    }
    return found;
}

impl put(plant_name: str, bed_name: str, count: int, planted: str, anyway: bool) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    day = check_day(planted);
    if count < 1 {
        raise Refused("plant at least one");
    }
    left = bed.room - used(bed);
    if count > left {
        raise Refused(f"bed '{bed.name}' has room for {left} more, not {count} (room {bed.room})");
    }
    harmed = conflicts(plant, bed);
    if harmed and not anyway {
        raise Conflict(f"{plant.name} and {', '.join(harmed)} harm each other in bed '{bed.name}'");
    }
    for p in plantings_in(bed) {
        if plant_of(p).name == plant.name and p.planted == day {
            p.count += count;
            return p;
        }
    }
    ids = [p.id for p in all_plantings()];
    planting = Planting(id=max(ids, default=0) + 1, count=count, planted=day);
    bed +>:Holds:+> planting;
    planting +>:Of:+> plant;
    return planting;
}

impl take(plant_name: str, bed_name: str, count: int) -> int {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    mine = [p for p in plantings_in(bed) if plant_of(p).name == plant.name];
    if not mine {
        raise NotFound(f"there is no {plant.name} in bed '{bed.name}'");
    }
    have = sum([p.count for p in mine]);
    if count > have {
        raise Refused(f"bed '{bed.name}' has only {have} {plant.name}, not {count}");
    }
    wanted = have if count < 1 else count;
    removed = 0;
    for p in reversed(mine) {
        if removed == wanted {
            break;
        }
        step = min(p.count, wanted - removed);
        removed += step;
        if step == p.count {
            del p;
        } else {
            p.count -= step;
        }
    }
    return removed;
}

impl water(bed_name: str, plant_name: str, day: str) -> list[Planting] {
    bed = find_bed(bed_name);
    when = check_day(day);
    chosen = plantings_in(bed);
    if plant_name.strip() {
        plant = find_plant(plant_name);
        chosen = [p for p in chosen if plant_of(p).name == plant.name];
        if not chosen {
            raise NotFound(f"there is no {plant.name} in bed '{bed.name}'");
        }
    }
    if not chosen {
        raise Refused(f"bed '{bed.name}' has nothing planted to water");
    }
    for p in chosen {
        p.watered = when;
    }
    return chosen;
}

impl seed {
    for (name, every, harvest) in BUILT_IN_PLANTS {
        root ++> Plant(name=name, water_every=every, harvest_after=harvest);
    }
    for (a, kind, b) in BUILT_IN_PAIRS {
        relate(a, kind, b);
    }
}

impl clear {
    for p in all_plantings() {
        del p;
    }
    for b in [root --> [?:Bed]] {
        del b;
    }
    for k in [root --> [?:Plant]] {
        del k;
    }
}

impl load(path: str) {
    clear();
    if not os.path.exists(path) {
        seed();
        return;
    }
    try {
        with open(path) as f {
            data = json.load(f);
        }
    } except ValueError as e {
        raise Refused(f"{path} is not a garden file: {e}");
    }
    for b in data.get("beds", []) {
        root ++> Bed(name=str(b["name"]), room=int(b["room"]));
    }
    for p in data.get("plants", []) {
        root ++> Plant(
            name=str(p["name"]),
            water_every=int(p["water_every"]),
            harvest_after=int(p["harvest_after"]),
        );
    }
    for r in data.get("pairs", []) {
        relate(str(r["a"]), str(r["kind"]), str(r["b"]));
    }
    for t in data.get("plantings", []) {
        bed = find_bed(str(t["bed"]));
        planting = Planting(
            id=int(t["id"]),
            count=int(t["count"]),
            planted=str(t["planted"]),
            watered=str(t.get("watered", "")),
        );
        bed +>:Holds:+> planting;
        planting +>:Of:+> find_plant(str(t["plant"]));
    }
}

impl save(path: str) {
    data = {
        "beds": [{"name": b.name, "room": b.room} for b in beds()],
        "plants": [
            {"name": p.name, "water_every": p.water_every, "harvest_after": p.harvest_after}
            for p in plants()
        ],
        "pairs": [{"a": r.a, "kind": r.kind, "b": r.b} for r in pairs()],
        "plantings": [
            {
                "id": t.id,
                "bed": bed_of(t).name,
                "plant": plant_of(t).name,
                "count": t.count,
                "planted": t.planted,
                "watered": t.watered,
            }
            for t in all_plantings()
        ],
    };
    tmp = path + ".tmp";
    with open(tmp, "w") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(tmp, path);
}
