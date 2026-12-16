impl clean(name: str) -> str {
    return " ".join(name.lower().split());
}

impl iso(day: str) -> str {
    try {
        return date.fromisoformat(day.strip()).isoformat();
    } except ValueError {
        raise Refused(f"'{day}' is not a date; write it as YYYY-MM-DD");
    }
}

impl today_iso -> str {
    return date.today().isoformat();
}

impl days_between(start: str, end: str) -> int {
    return (date.fromisoformat(end) - date.fromisoformat(start)).days;
}

impl beds -> list[Bed] {
    return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name });
}

impl plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

impl all_plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl free(bed: Bed) -> int {
    return bed.room - used(bed);
}

impl helps(a: Plant) -> list[Plant] {
    return [a ->:Helps:->];
}

impl harms(a: Plant) -> list[Plant] {
    return [a ->:Harms:->];
}

impl bed_candidates(name: str) -> list[str] {
    wanted = clean(name);
    found = [wanted];
    if wanted.startswith("bed ") {
        found.append(wanted[4:].strip());
    } else {
        found.append("bed " + wanted);
    }
    return found;
}

impl plant_candidates(name: str) -> list[str] {
    wanted = clean(name);
    found = [wanted];
    if wanted.endswith("ies") {
        found.append(wanted[:-3] + "y");
    }
    if wanted.endswith("oes") or wanted.endswith("hes") or wanted.endswith("ses") {
        found.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        found.append(wanted[:-1]);
    }
    return found;
}

impl find_bed(name: str) -> Bed {
    for wanted in bed_candidates(name) {
        hits = [root --> [?:Bed, name == wanted]];
        if hits {
            return hits[0];
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise BadName(f"there is no bed called '{name}' (beds: {known})");
}

impl find_plant(name: str) -> Plant {
    for wanted in plant_candidates(name) {
        hits = [root --> [?:Plant, name == wanted]];
        if hits {
            return hits[0];
        }
    }
    raise BadName(f"there is no plant called '{name}' (see `plotkeeper plants`)");
}

impl has_bed(name: str) -> bool {
    try {
        find_bed(name);
        return True;
    } except BadName {
        return False;
    }
}

impl has_plant(name: str) -> bool {
    try {
        find_plant(name);
        return True;
    } except BadName {
        return False;
    }
}

impl add_bed(name: str, room: int) -> Bed {
    called = clean(name);
    if not called {
        raise BadName("a bed needs a name");
    }
    if has_bed(called) {
        raise BadName(f"there is a bed called '{find_bed(called).name}' already");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    return root ++> Bed(name=called, room=room);
}

impl remove_bed(name: str) -> int {
    bed = find_bed(name);
    gone = 0;
    for p in plantings_in(bed) {
        gone += p.count;
        drop_planting(p);
    }
    del bed;
    return gone;
}

impl add_plant(name: str, water_days: int, harvest_days: int) -> Plant {
    called = clean(name);
    if not called {
        raise BadName("a plant needs a name");
    }
    if [root --> [?:Plant, name == called]] {
        raise BadName(f"there is a plant called '{called}' already");
    }
    if water_days < 1 or harvest_days < 1 {
        raise Refused("days between watering and days to harvest are at least 1");
    }
    return root ++> Plant(name=called, water_days=water_days, harvest_days=harvest_days);
}

impl relate(first: str, how: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a.name == b.name {
        raise Refused("a plant is not paired with itself");
    }
    if how == "helps" {
        if b in harms(a) {
            raise Refused(f"{a.name} is already said to harm {b.name}");
        }
        if b in helps(a) {
            return f"{a.name} already helps {b.name}";
        }
        a +>:Helps:+> b;
        return f"{a.name} helps {b.name}";
    }
    if how == "harms" {
        if b in helps(a) {
            raise Refused(f"{a.name} is already said to help {b.name}");
        }
        if b in harms(a) {
            return f"{a.name} already harms {b.name}";
        }
        a +>:Harms:+> b;
        return f"{a.name} harms {b.name}";
    }
    raise Refused(f"a pair is 'helps' or 'harms', not '{how}'");
}

impl pairs(how: str) -> list[tuple[str, str]] {
    found: list[tuple[str, str]] = [];
    for a in plants() {
        others = helps(a) if how == "helps" else harms(a);
        for b in others {
            found.append((a.name, b.name));
        }
    }
    return found;
}

impl bad_neighbours(plant: Plant, bed: Bed) -> list[str] {
    problems: list[str] = [];
    for there in sorted({plant_of(p).name for p in plantings_in(bed)}) {
        other = find_plant(there);
        if other in harms(plant) {
            problems.append(f"{plant.name} harms {other.name}");
        }
        if plant in harms(other) and other.name != plant.name {
            problems.append(f"{other.name} harms {plant.name}");
        }
    }
    return problems;
}

impl good_neighbours(plant: Plant, bed: Bed) -> list[str] {
    reasons: list[str] = [];
    for there in sorted({plant_of(p).name for p in plantings_in(bed)}) {
        other = find_plant(there);
        if other in helps(plant) {
            reasons.append(f"{plant.name} helps {other.name}");
        }
        if plant in helps(other) {
            reasons.append(f"{other.name} helps {plant.name}");
        }
    }
    return reasons;
}

impl put(plant_name: str, bed_name: str, count: int, on: str, anyway: bool) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    day = iso(on) if on else today_iso();
    if count < 1 {
        raise Refused("plant at least one");
    }
    room = free(bed);
    if count > room {
        raise Refused(
            f"bed {bed.name} has room for {room} more, not {count} (it holds {used(bed)} of "
            f"{bed.room})",
        );
    }
    problems = bad_neighbours(plant, bed);
    if problems and not anyway {
        raise Harmful(
            f"{plant.name} would share bed {bed.name} with a bad neighbour: " + "; ".join(problems)
        );
    }
    for p in plantings_in(bed) {
        if plant_of(p).name == plant.name and p.planted == day {
            p.count += count;
            return p;
        }
    }
    made = bed +>:Holds:+> Planting(count=count, planted=day, watered=day);
    made +>:Of:+> plant;
    return made;
}

impl drop_planting(p: Planting) {
    del p;
}

impl take_out(plant_name: str, bed_name: str, count: int) -> int {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    mine = [p for p in plantings_in(bed) if plant_of(p).name == plant.name];
    if not mine {
        raise BadName(f"there is no {plant.name} in bed {bed.name}");
    }
    left = count if count > 0 else sum([p.count for p in mine]);
    gone = 0;
    for p in sorted(mine, key=lambda (q: Planting) -> str { q.planted }) {
        if left <= 0 {
            break;
        }
        if p.count <= left {
            left -= p.count;
            gone += p.count;
            drop_planting(p);
        } else {
            p.count -= left;
            gone += left;
            left = 0;
        }
    }
    return gone;
}

impl water(bed_name: str, plant_name: str, on: str) -> int {
    bed = find_bed(bed_name);
    day = iso(on) if on else today_iso();
    wanted = find_plant(plant_name).name if plant_name else "";
    done = 0;
    for p in plantings_in(bed) {
        if not wanted or plant_of(p).name == wanted {
            p.watered = day;
            done += 1;
        }
    }
    if done == 0 and wanted {
        raise BadName(f"there is no {wanted} in bed {bed.name}");
    }
    return done;
}

impl needs_water(on: str) -> list[Due] {
    day = iso(on) if on else today_iso();
    found: list[Due] = [];
    for p in all_plantings() {
        plant = plant_of(p);
        since = days_between(p.watered, day);
        if since >= plant.water_days {
            found.append(Due(bed=bed_of(p).name, plant=plant.name, count=p.count, days=since));
        }
    }
    return found;
}

impl ready_to_harvest(on: str) -> list[Due] {
    day = iso(on) if on else today_iso();
    found: list[Due] = [];
    for p in all_plantings() {
        plant = plant_of(p);
        grown = days_between(p.planted, day);
        if grown >= plant.harvest_days {
            found.append(
                Due(
                    bed=bed_of(p).name,
                    plant=plant.name,
                    count=p.count,
                    days=grown - plant.harvest_days,
                ),
            );
        }
    }
    return found;
}

impl what_fits(bed_name: str) -> list[Fit] {
    bed = find_bed(bed_name);
    good: list[Fit] = [];
    fine: list[Fit] = [];
    bad: list[Fit] = [];
    for plant in plants() {
        problems = bad_neighbours(plant, bed);
        reasons = good_neighbours(plant, bed);
        if problems {
            bad.append(Fit(plant=plant.name, verdict="bad", reasons=problems));
        } elif reasons {
            good.append(Fit(plant=plant.name, verdict="good", reasons=reasons));
        } else {
            fine.append(Fit(plant=plant.name, verdict="fine"));
        }
    }
    return good + fine + bad;
}

impl Affected.begin with Root entry {
    for s in self.starts {
        self.seen.add(jid(s));
    }
    visit self.starts;
}

impl Affected.spread with Planting entry {
    bed = bed_of(here);
    helped = {jid(q) for q in helps(plant_of(here))};
    for other in plantings_in(bed) {
        if jid(plant_of(other)) in helped and jid(other) not in self.seen {
            self.seen.add(jid(other));
            self.found.append(other);
            visit other;
        }
    }
}

impl removal_starts(plant_name: str, bed_name: str) -> list[Planting] {
    plant = find_plant(plant_name);
    where = [find_bed(bed_name)] if bed_name else beds();
    starts = [p for b in where for p in plantings_in(b) if plant_of(p).name == plant.name];
    if not starts {
        place = f"bed {where[0].name}" if bed_name else "the garden";
        raise BadName(f"there is no {plant.name} in {place}");
    }
    return starts;
}

impl affected_by_removal(plant_name: str, bed_name: str) -> list[Planting] {
    w = root spawn Affected(starts=removal_starts(plant_name, bed_name));
    return w.found;
}

impl forget_all {
    for n in [root -->] {
        if isinstance(n, Bed) {
            for p in plantings_in(n) {
                drop_planting(p);
            }
        }
    }
    for n in [root -->] {
        del n;
    }
}

impl seed {
    for (name, w, h) in BUILTIN_PLANTS {
        root ++> Plant(name=name, water_days=w, harvest_days=h);
    }
    for (a, b) in BUILTIN_HELPS {
        relate(a, "helps", b);
    }
    for (a, b) in BUILTIN_HARMS {
        relate(a, "harms", b);
    }
}

impl load(path: str) {
    forget_all();
    if not os.path.exists(path) {
        seed();
        return;
    }
    with open(path) as f {
        kept: dict[str, any] = json.load(f);
    }
    for p in kept["plants"] {
        root ++> Plant(
            name=str(p["name"]),
            water_days=int(p["water_days"]),
            harvest_days=int(p["harvest_days"]),
        );
    }
    for pair in kept["helps"] {
        relate(str(pair[0]), "helps", str(pair[1]));
    }
    for pair in kept["harms"] {
        relate(str(pair[0]), "harms", str(pair[1]));
    }
    for b in kept["beds"] {
        root ++> Bed(name=str(b["name"]), room=int(b["room"]));
    }
    for p in kept["plantings"] {
        bed = find_bed(str(p["bed"]));
        made = bed +>:Holds:+> Planting(
            count=int(p["count"]), planted=str(p["planted"]), watered=str(p["watered"])
        );
        made +>:Of:+> find_plant(str(p["plant"]));
    }
}

impl save(path: str) {
    kept: dict[str, any] = {
        "beds": [{"name": b.name, "room": b.room} for b in beds()],
        "plants": [
            {"name": p.name, "water_days": p.water_days, "harvest_days": p.harvest_days}
            for p in plants()
        ],
        "helps": [[a, b] for (a, b) in pairs("helps")],
        "harms": [[a, b] for (a, b) in pairs("harms")],
        "plantings": [
            {
                "bed": bed_of(p).name,
                "plant": plant_of(p).name,
                "count": p.count,
                "planted": p.planted,
                "watered": p.watered,
            }
            for p in all_plantings()
        ],
    };
    fresh = path + ".new";
    with open(fresh, "w") as f {
        json.dump(kept, f, indent=2);
        f.write("\n");
    }
    os.replace(fresh, path);
}
