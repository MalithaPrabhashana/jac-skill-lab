impl tidy(name: str) -> str {
    return " ".join(name.lower().split());
}

impl today_iso -> str {
    if pretend_today != "" {
        return pretend_today;
    }
    return date.today().isoformat();
}

impl set_today(text: str) {
    pretend_today = "";
    pretend_today = check_date(text);
}

impl check_date(text: str) -> str {
    if text == "" {
        return today_iso();
    }
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise ValueError(f"'{text}' is not a date like 2026-05-01");
    }
}

impl seed_builtins {
    for (name, every, after) in BUILTIN_PLANTS {
        root ++> Plant(name=name, water_every=every, harvest_after=after);
    }
    for (a, b) in BUILTIN_HELPS {
        find_plant(a) +>:Helps:+> find_plant(b);
    }
    for (a, b) in BUILTIN_HARMS {
        find_plant(a) +>:Harms:+> find_plant(b);
    }
}

impl clear_garden {
    for b in beds() {
        for there in plantings_in(b) {
            del there;
        }
        del b;
    }
    for p in plants() {
        del p;
    }
}

impl beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl plants -> list[Plant] {
    return [root --> [?:Plant]];
}

impl find_bed(name: str) -> Bed {
    wanted = tidy(name);
    tries = [wanted];
    if wanted.startswith("bed ") {
        tries.append(wanted[4:].strip());
    } else {
        tries.append("bed " + wanted);
    }
    for t in tries {
        found = [root --> [?:Bed, name == t]];
        if found {
            return found[0];
        }
    }
    known = ", ".join([b.name for b in beds()]) or "none yet";
    raise WrongName(f"there is no bed called '{name}' (beds: {known})");
}

impl find_plant(name: str) -> Plant {
    wanted = tidy(name);
    tries = [wanted];
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        found = [root --> [?:Plant, name == t]];
        if found {
            return found[0];
        }
    }
    raise WrongName(f"there is no plant called '{name}' (see `plotkeeper plants`)");
}

impl add_bed(name: str, room: int) -> Bed {
    called = tidy(name);
    if called == "" {
        raise WrongName("a bed needs a name");
    }
    if [root --> [?:Bed, name == called]] {
        raise WrongName(f"there is already a bed called '{called}'");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    return root ++> Bed(name=called, room=room);
}

impl remove_bed(name: str) -> int {
    b = find_bed(name);
    gone = 0;
    for p in plantings_in(b) {
        gone += p.count;
        del p;
    }
    del b;
    return gone;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    called = tidy(name);
    if called == "" {
        raise WrongName("a plant needs a name");
    }
    if [root --> [?:Plant, name == called]] {
        raise WrongName(f"there is already a plant called '{called}'");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    return root ++> Plant(name=called, water_every=water_every, harvest_after=harvest_after);
}

impl add_pair(first: str, relation: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a is b {
        raise Refused("a plant cannot be paired with itself");
    }
    if relation == "helps" {
        if harms(a, b) {
            raise Refused(f"{a.name} is already recorded as harming {b.name}");
        }
        if not helps(a, b) {
            a +>:Helps:+> b;
        }
    } elif relation == "harms" {
        if helps(a, b) {
            raise Refused(f"{a.name} is already recorded as helping {b.name}");
        }
        if not harms(a, b) {
            a +>:Harms:+> b;
        }
    } else {
        raise Refused(f"a pair is 'helps' or 'harms', not '{relation}'");
    }
    return f"{a.name} {relation} {b.name}";
}

impl plantings_in(b: Bed) -> list[Planting] {
    return [b ->:Holds:->];
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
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

impl conflicts(b: Bed, p: Plant) -> list[str] {
    notes: list[str] = [];
    seen: set[str] = set();
    for there in plantings_in(b) {
        other = plant_of(there);
        if other.name in seen {
            continue;
        }
        seen.add(other.name);
        if harms(p, other) {
            notes.append(f"{p.name} harms {other.name}");
        }
        if harms(other, p) {
            notes.append(f"{other.name} harms {p.name}");
        }
    }
    return notes;
}

impl plant_in(plant_name: str, bed_name: str, count: int, on: str, despite_harm: bool) -> Planting {
    when = check_date(on);
    p = find_plant(plant_name);
    b = find_bed(bed_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    left = b.room - used(b);
    if count > left {
        raise Refused(f"{b.name} has room for {left} more, not {count}");
    }
    clash = conflicts(b, p);
    if clash and not despite_harm {
        raise Harmful(f"not planted: in {b.name}, " + "; ".join(clash));
    }
    planting = b +>:Holds:+> Planting(count=count, planted=when, watered=when);
    planting +>:Of:+> p;
    return planting;
}

impl unplant(plant_name: str, bed_name: str, count: int) -> int {
    p = find_plant(plant_name);
    b = find_bed(bed_name);
    mine = [there for there in plantings_in(b) if plant_of(there) is p];
    if not mine {
        raise WrongName(f"there is no {p.name} in {b.name}");
    }
    want = count if count > 0 else sum([there.count for there in mine]);
    gone = 0;
    for there in reversed(mine) {
        if gone >= want {
            break;
        }
        take = min(there.count, want - gone);
        gone += take;
        if take == there.count {
            del there;
        } else {
            there.count -= take;
        }
    }
    return gone;
}

impl water(bed_name: str, plant_name: str, on: str) -> int {
    when = check_date(on);
    b = find_bed(bed_name);
    only: Plant | None = None;
    if plant_name != "" {
        only = find_plant(plant_name);
    }
    done = 0;
    for there in plantings_in(b) {
        if only is None or plant_of(there) is only {
            there.watered = when;
            done += 1;
        }
    }
    if done == 0 and only is not None {
        raise WrongName(f"there is no {only.name} in {b.name}");
    }
    return done;
}

impl due_on(start: str, days: int) -> date {
    return date.fromisoformat(start) + timedelta(days=days);
}
