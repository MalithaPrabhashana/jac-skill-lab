impl HarmWarning.__str__ -> str {
    return f"{self.plant} and {', '.join(self.harmed)} harm each other in {self.bed}";
}

impl garden -> Garden {
    found = [root --> [?:Garden]];
    if found {
        return found[0];
    }
    return root ++> Garden();
}

impl new_garden -> Garden {
    for old in [root --> [?:Garden]] {
        root del --> old;
    }
    return root ++> Garden();
}

impl seed_garden -> Garden {
    g = new_garden();
    for (name, water, harvest) in BUILTIN_PLANTS {
        g +>:Knows:+> Plant(name=name, water_every=water, harvest_after=harvest);
    }
    for (a, b) in BUILTIN_HELPS {
        find_plant(a) +>:Helps:+> find_plant(b);
    }
    for (a, b) in BUILTIN_HARMS {
        find_plant(a) +>:Harms:+> find_plant(b);
    }
    return g;
}

impl beds -> list[Bed] {
    return [garden() ->:HasBed:->];
}

impl plants -> list[Plant] {
    return sorted([garden() ->:Knows:->], key=lambda (p: Plant) -> str { p.name });
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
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

impl room_left(bed: Bed) -> int {
    return bed.room - used(bed);
}

impl plants_in(bed: Bed) -> list[Plant] {
    out: list[Plant] = [];
    for p in plantings_in(bed) {
        kind = plant_of(p);
        if kind not in out {
            out.append(kind);
        }
    }
    return out;
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl clash(a: Plant, b: Plant) -> bool {
    return harms(a, b) or harms(b, a);
}

impl bed_key(name: str) -> str {
    key = " ".join(name.lower().split());
    if key.startswith("bed ") {
        return key[4:];
    }
    return key;
}

impl find_bed(name: str) -> Bed {
    wanted = bed_key(name);
    for b in beds() {
        if bed_key(b.name) == wanted {
            return b;
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise NotFound(f"no bed called '{name}' (beds: {known})");
}

impl plant_key(name: str) -> str {
    return " ".join(name.lower().split());
}

impl find_plant(name: str) -> Plant {
    key = plant_key(name);
    tries = [key];
    if key.endswith("oes") {
        tries.append(key[:-2]);
    }
    if key.endswith("ies") {
        tries.append(key[:-3] + "y");
    }
    if key.endswith("s") {
        tries.append(key[:-1]);
    }
    for t in tries {
        found = [garden() ->:Knows:-> [?:Plant, name == t]];
        if found {
            return found[0];
        }
    }
    raise NotFound(f"no plant called '{name}' (`plotkeeper plants` lists them)");
}

impl add_bed(name: str, room: int) -> Bed {
    if bed_key(name) == "" {
        raise Refused("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    for b in beds() {
        if bed_key(b.name) == bed_key(name) {
            raise Refused(f"there is a bed called '{b.name}' already");
        }
    }
    return garden() +>:HasBed:+> Bed(name=" ".join(name.split()), room=room);
}

impl remove_bed(name: str) -> int {
    bed = find_bed(name);
    gone = len(plantings_in(bed));
    garden() del ->:HasBed:-> bed;
    return gone;
}

impl resize_bed(name: str, room: int) -> Bed {
    bed = find_bed(name);
    if room < used(bed) {
        raise Refused(f"{bed.name} holds {used(bed)} plants already");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    bed.room = room;
    return bed;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    key = plant_key(name);
    if key == "" {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    if [garden() ->:Knows:-> [?:Plant, name == key]] {
        raise Refused(f"there is a plant called '{key}' already");
    }
    return garden() +>:Knows:+> Plant(
        name=key, water_every=water_every, harvest_after=harvest_after
    );
}

impl add_pair(a: str, b: str, helpful: bool) -> str {
    pa = find_plant(a);
    pb = find_plant(b);
    if pa == pb {
        raise Refused("a plant cannot help or harm itself");
    }
    pa del ->:Helps:-> pb;
    pa del ->:Harms:-> pb;
    if helpful {
        pa +>:Helps:+> pb;
        return f"{pa.name} helps {pb.name}";
    }
    pa +>:Harms:+> pb;
    return f"{pa.name} harms {pb.name}";
}

impl harmed_by_planting(kind: Plant, bed: Bed) -> list[str] {
    return [other.name for other in plants_in(bed) if other != kind and clash(kind, other)];
}

impl plant(name: str, bed_name: str, count: int, on: date, force: bool = False) -> Planting {
    kind = find_plant(name);
    bed = find_bed(bed_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    if count > room_left(bed) {
        raise Refused(f"{bed.name} has room for {room_left(bed)} more, not {count}");
    }
    harmed = harmed_by_planting(kind, bed);
    if harmed and not force {
        raise HarmWarning(plant=kind.name, bed=bed.name, harmed=harmed);
    }
    for p in plantings_in(bed) {
        if plant_of(p) == kind and p.planted == on {
            p.count += count;
            return p;
        }
    }
    planting = bed +>:Holds:+> Planting(count=count, planted=on);
    planting +>:Of:+> kind;
    return planting;
}

impl unplant(name: str, bed_name: str, count: int = 0) -> int {
    kind = find_plant(name);
    bed = find_bed(bed_name);
    mine = sorted(
        [p for p in plantings_in(bed) if plant_of(p) == kind],
        key=lambda (p: Planting) -> date { p.planted },
    );
    if not mine {
        raise NotFound(f"no {kind.name} in {bed.name}");
    }
    have = sum([p.count for p in mine]);
    left = have if count <= 0 else min(count, have);
    taken = 0;
    for p in mine {
        if taken == left {
            break;
        }
        take = min(p.count, left - taken);
        taken += take;
        if take == p.count {
            bed del ->:Holds:-> p;
        } else {
            p.count -= take;
        }
    }
    return taken;
}

impl water(bed_name: str, name: str, on: date) -> int {
    bed = find_bed(bed_name);
    kind: Plant | None = None;
    if name != "" {
        kind = find_plant(name);
    }
    done = 0;
    for p in plantings_in(bed) {
        if kind is None or plant_of(p) == kind {
            p.watered = on;
            done += 1;
        }
    }
    if done == 0 {
        what = kind.name if kind is not None else "anything";
        raise NotFound(f"no {what} planted in {bed.name}");
    }
    return done;
}

impl garden_to_json -> dict[str, any] {
    out_plants: list[dict[str, any]] = [];
    for p in plants() {
        out_plants.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
            "helps": sorted([o.name for o in [p ->:Helps:->]]),
            "harms": sorted([o.name for o in [p ->:Harms:->]]),
        });
    }
    out_beds: list[dict[str, any]] = [];
    for b in beds() {
        rows: list[dict[str, any]] = [];
        for pl in plantings_in(b) {
            rows.append({
                "plant": plant_of(pl).name,
                "count": pl.count,
                "planted": pl.planted.isoformat(),
                "watered": pl.watered.isoformat() if pl.watered is not None else None,
            });
        }
        out_beds.append({"name": b.name, "room": b.room, "plantings": rows});
    }
    return {"plants": out_plants, "beds": out_beds};
}

impl garden_from_json(data: dict[str, any]) -> Garden {
    g = new_garden();
    kept_plants: list[dict[str, any]] = data.get("plants", []);
    for row in kept_plants {
        g +>:Knows:+> Plant(
            name=str(row["name"]),
            water_every=int(row["water_every"]),
            harvest_after=int(row["harvest_after"]),
        );
    }
    for row in kept_plants {
        here_plant = find_plant(str(row["name"]));
        helped: list[str] = row.get("helps", []);
        harmed: list[str] = row.get("harms", []);
        for other in helped {
            here_plant +>:Helps:+> find_plant(other);
        }
        for other in harmed {
            here_plant +>:Harms:+> find_plant(other);
        }
    }
    kept_beds: list[dict[str, any]] = data.get("beds", []);
    for row in kept_beds {
        bed = g +>:HasBed:+> Bed(name=str(row["name"]), room=int(row["room"]));
        rows: list[dict[str, any]] = row.get("plantings", []);
        for pr in rows {
            watered_text = pr.get("watered");
            planting = bed +>:Holds:+> Planting(
                count=int(pr["count"]),
                planted=date.fromisoformat(str(pr["planted"])),
                watered=date.fromisoformat(str(watered_text)) if watered_text else None,
            );
            planting +>:Of:+> find_plant(str(pr["plant"]));
        }
    }
    return g;
}

impl load_garden(path: str = GARDEN_FILE) -> Garden {
    if not os.path.exists(path) {
        return seed_garden();
    }
    with open(path) as f {
        data: dict[str, any] = json.loads(f.read());
        return garden_from_json(data);
    }
}

impl save_garden(path: str = GARDEN_FILE) {
    text = json.dumps(garden_to_json(), indent=2);
    tmp = path + ".tmp";
    with open(tmp, "w") as f {
        f.write(text + "\n");
    }
    os.replace(tmp, path);
}

impl describe_beds -> str {
    if not beds() {
        return "No beds yet. Add one with `plotkeeper add-bed NAME ROOM`.";
    }
    lines: list[str] = [];
    for b in beds() {
        lines.append(f"{b.name}: {used(b)} of {b.room} places used");
        for p in plantings_in(b) {
            watered = p.watered.isoformat() if p.watered is not None else "not yet";
            lines.append(
                f"  {p.count} x {plant_of(p).name}, planted {p.planted.isoformat()}, watered "
                f"{watered}",
            );
        }
    }
    return "\n".join(lines);
}

impl describe_plants -> str {
    lines = ["plant          water every   harvest after"];
    for p in plants() {
        lines.append(f"{p.name:<14} {p.water_every:>3} days      {p.harvest_after:>3} days");
    }
    return "\n".join(lines);
}

impl describe_pairs(name: str = "") -> str {
    chosen = plants() if name == "" else [find_plant(name)];
    lines: list[str] = [];
    for p in chosen {
        for o in [p ->:Helps:->] {
            lines.append(f"{p.name} helps {o.name}");
        }
        for o in [p ->:Harms:->] {
            lines.append(f"{p.name} harms {o.name}");
        }
        if name != "" {
            for o in [p <-:Helps:<-] {
                lines.append(f"{o.name} helps {p.name}");
            }
            for o in [p <-:Harms:<-] {
                lines.append(f"{o.name} harms {p.name}");
            }
        }
    }
    if not lines {
        return "No pairs known" + (f" for {name}." if name else ".");
    }
    return "\n".join(lines);
}
