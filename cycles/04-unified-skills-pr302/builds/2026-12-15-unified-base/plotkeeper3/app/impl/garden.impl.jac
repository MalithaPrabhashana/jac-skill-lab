impl Spread.begin with Root entry {
    for s in self.starts {
        self.seen.add(jid(s));
    }
    visit self.starts;
}

impl Spread.reach with Planting entry {
    mine = plant_of(here);
    bed = bed_of(here);
    helped = [mine ->:Helps:->];
    for other in [bed ->:Holds:->] {
        theirs = plant_of(other);
        if jid(other) in self.seen or theirs in self.removed {
            continue;
        }
        if theirs in helped {
            self.seen.add(jid(other));
            self.found.append(
                Effect(
                    bed=bed.name,
                    plant=theirs.name,
                    count=other.count,
                    planted=other.planted,
                    helped_by=mine.name,
                ),
            );
            visit other;
        }
    }
}

impl clean(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl plant_of(p: Planting) -> Plant {
    return [p ->:Of:->][0];
}

impl bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

impl all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

impl all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

impl plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

impl used(bed: Bed) -> int {
    return sum([p.count for p in plantings_in(bed)]);
}

impl room_left(bed: Bed) -> int {
    return bed.size - used(bed);
}

impl bed_names -> str {
    names = [b.name for b in all_beds()];
    return ", ".join(names) if names else "none yet";
}

impl lookup_bed(name: str) -> Bed | None {
    wanted = clean(name);
    beds = all_beds();
    for b in beds {
        if clean(b.name) == wanted {
            return b;
        }
    }
    alt = wanted[4:].strip() if wanted.startswith("bed ") else "bed " + wanted;
    for b in beds {
        if clean(b.name) == alt {
            return b;
        }
    }
    return None;
}

impl find_bed(name: str) -> Bed {
    found = lookup_bed(name);
    if found is None {
        raise UnknownName(f"there is no bed called '{name}' (beds: {bed_names()})");
    }
    return found;
}

impl lookup_plant(name: str) -> Plant | None {
    wanted = clean(name);
    tries = [wanted];
    if wanted.endswith("ies") {
        tries.append(wanted[:-3] + "y");
    }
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
    return None;
}

impl find_plant(name: str) -> Plant {
    found = lookup_plant(name);
    if found is None {
        known = ", ".join([p.name for p in all_plants()]);
        raise UnknownName(f"there is no plant called '{name}' (plants: {known})");
    }
    return found;
}

impl helps(a: Plant, b: Plant) -> bool {
    return b in [a ->:Helps:->];
}

impl harms(a: Plant, b: Plant) -> bool {
    return b in [a ->:Harms:->];
}

impl add_bed(name: str, size: int) -> Bed {
    title = " ".join(name.strip().split());
    if not title {
        raise Refused("a bed needs a name");
    }
    if size < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    if lookup_bed(title) is not None {
        raise Refused(f"there is already a bed called '{title}'");
    }
    return root ++> Bed(name=title, size=size);
}

impl remove_bed(name: str) -> int {
    bed = find_bed(name);
    gone = 0;
    for p in plantings_in(bed) {
        gone += p.count;
        del p;
    }
    del bed;
    return gone;
}

impl resize_bed(name: str, size: int) -> Bed {
    bed = find_bed(name);
    if size < used(bed) {
        raise Refused(f"{bed.name} already holds {used(bed)} plants, more than {size}");
    }
    bed.size = size;
    return bed;
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    title = clean(name);
    if not title {
        raise Refused("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    if [root --> [?:Plant, name == title]] {
        raise Refused(f"there is already a plant called '{title}'");
    }
    return root ++> Plant(name=title, water_every=water_every, harvest_after=harvest_after);
}

impl add_pair(first: str, relation: str, second: str) -> Pair {
    a = find_plant(first);
    b = find_plant(second);
    how = clean(relation);
    if how not in ["helps", "harms"] {
        raise Refused(f"a pair is 'helps' or 'harms', not '{relation}'");
    }
    if a == b {
        raise Refused("a plant cannot help or harm itself");
    }
    if helps(a, b) or harms(a, b) {
        already = "helps" if helps(a, b) else "harms";
        raise Refused(f"{a.name} already {already} {b.name}");
    }
    if how == "helps" {
        a +>:Helps:+> b;
    } else {
        a +>:Harms:+> b;
    }
    return Pair(helper=a.name, relation=how, other=b.name);
}

impl all_pairs(about: str = "") -> list[Pair] {
    focus: Plant | None = None;
    if about.strip() {
        focus = find_plant(about);
    }
    found: list[Pair] = [];
    for a in all_plants() {
        for b in [a ->:Helps:->] {
            found.append(Pair(helper=a.name, relation="helps", other=b.name));
        }
        for b in [a ->:Harms:->] {
            found.append(Pair(helper=a.name, relation="harms", other=b.name));
        }
    }
    if focus is not None {
        named = focus.name;
        found = [p for p in found if p.helper == named or p.other == named];
    }
    return found;
}

impl conflicts(bed: Bed, plant: Plant) -> list[Conflict] {
    found: list[Conflict] = [];
    seen: set[str] = set();
    for p in plantings_in(bed) {
        other = plant_of(p);
        if other.name in seen or other == plant {
            continue;
        }
        seen.add(other.name);
        if harms(plant, other) {
            found.append(Conflict(plant=plant.name, neighbour=other.name, plant_harms=True));
        }
        if harms(other, plant) {
            found.append(Conflict(plant=plant.name, neighbour=other.name, plant_harms=False));
        }
    }
    return found;
}

impl describe_conflict(c: Conflict) -> str {
    if c.plant_harms {
        return f"{c.plant} harms {c.neighbour}";
    }
    return f"{c.neighbour} harms {c.plant}";
}

impl sow(bed_name: str, plant_name: str, count: int, on: date, anyway: bool = False) -> Planting {
    bed = find_bed(bed_name);
    what = find_plant(plant_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    room = room_left(bed);
    if count > room {
        raise Refused(
            f"{bed.name} has room for {room} more plant{'' if room == 1 else 's'}, not {count}"
        );
    }
    clashes = conflicts(bed, what);
    if clashes and not anyway {
        said = "; ".join([describe_conflict(c) for c in clashes]);
        raise HarmWarning(
            f"{what.name} would share {bed.name} with a plant it does not get on with: {said}"
        );
    }
    for p in plantings_in(bed) {
        if plant_of(p) == what and p.planted == on {
            p.count += count;
            return p;
        }
    }
    made = bed +>:Holds:+> Planting(count=count, planted=on, watered=on);
    made +>:Of:+> what;
    return made;
}

impl unplant(bed_name: str, plant_name: str, count: int = 0) -> int {
    bed = find_bed(bed_name);
    what = find_plant(plant_name);
    mine = [p for p in plantings_in(bed) if plant_of(p) == what];
    if not mine {
        raise UnknownName(f"there is no {what.name} in {bed.name}");
    }
    total = sum([p.count for p in mine]);
    left = total if count < 1 else min(count, total);
    taken = 0;
    for p in reversed(mine) {
        if taken >= left {
            break;
        }
        step = min(p.count, left - taken);
        taken += step;
        if step == p.count {
            del p;
        } else {
            p.count -= step;
        }
    }
    return taken;
}

impl mark_watered(bed_name: str, plant_name: str, on: date) -> list[Planting] {
    bed = find_bed(bed_name);
    mine = plantings_in(bed);
    if plant_name.strip() {
        what = find_plant(plant_name);
        mine = [p for p in mine if plant_of(p) == what];
        if not mine {
            raise UnknownName(f"there is no {what.name} in {bed.name}");
        }
    }
    for p in mine {
        if p.watered < on {
            p.watered = on;
        }
    }
    return mine;
}

impl water_due(p: Planting) -> date {
    return p.watered + timedelta(days=plant_of(p).water_every);
}

impl harvest_due(p: Planting) -> date {
    return p.planted + timedelta(days=plant_of(p).harvest_after);
}

impl every_planting -> list[Planting] {
    found: list[Planting] = [];
    for b in all_beds() {
        found.extend(plantings_in(b));
    }
    return found;
}

impl needs_water(today: date) -> list[Planting] {
    return [p for p in every_planting() if water_due(p) <= today];
}

impl ready_to_harvest(today: date) -> list[Planting] {
    return [p for p in every_planting() if harvest_due(p) <= today];
}

impl what_fits(bed_name: str) -> Fit {
    bed = find_bed(bed_name);
    here_now: dict[str, int] = {};
    for p in plantings_in(bed) {
        n = plant_of(p).name;
        here_now[n] = here_now.get(n, 0) + p.count;
    }
    neighbours = [find_plant(n) for n in here_now];
    good: list[Candidate] = [];
    bad: list[Excluded] = [];
    for candidate in all_plants() {
        clashes = conflicts(bed, candidate);
        if clashes {
            bad.append(
                Excluded(plant=candidate.name, reasons=[describe_conflict(c) for c in clashes])
            );
            continue;
        }
        good.append(
            Candidate(
                plant=candidate.name,
                helps=[n.name for n in neighbours if n != candidate and helps(candidate, n)],
                helped_by=[n.name for n in neighbours if n != candidate and helps(n, candidate)],
                already=here_now.get(candidate.name, 0),
            ),
        );
    }
    good = sorted(
        good,
        key=lambda (c: Candidate) -> tuple[int, str] {
            (-(len(c.helps) + len(c.helped_by)), c.plant)
        },
    );
    return Fit(bed=bed.name, room=room_left(bed), good=good, bad=bad);
}

impl affected_by_removal(plant_name: str, bed_name: str = "") -> list[Effect] {
    gone = find_plant(plant_name);
    beds = all_beds();
    if bed_name.strip() {
        beds = [find_bed(bed_name)];
    }
    starts: list[Planting] = [];
    for b in beds {
        for p in plantings_in(b) {
            if plant_of(p) == gone {
                starts.append(p);
            }
        }
    }
    if not starts {
        where = beds[0].name if bed_name.strip() else "the garden";
        raise UnknownName(f"there is no {gone.name} in {where}");
    }
    walk = root spawn Spread(removed=[gone], starts=starts);
    return walk.found;
}

impl clear_garden {
    for b in all_beds() {
        for p in plantings_in(b) {
            del p;
        }
        del b;
    }
    for kind in [root --> [?:Plant]] {
        del kind;
    }
}

impl seed_garden {
    clear_garden();
    for (name, water, harvest) in STARTER_PLANTS {
        add_plant(name, water, harvest);
    }
    for (a, how, b) in STARTER_PAIRS {
        add_pair(a, how, b);
    }
}

impl garden_path(folder: str = "") -> str {
    return os.path.join(folder or os.getcwd(), GARDEN_FILE);
}

impl load_garden(path: str) {
    if not os.path.exists(path) {
        seed_garden();
        return;
    }
    clear_garden();
    try {
        with open(path, encoding="utf-8") as f {
            data = json.load(f);
        }
        for p in data["plants"] {
            add_plant(str(p["name"]), int(p["water_every"]), int(p["harvest_after"]));
        }
        for pr in data["pairs"] {
            add_pair(str(pr["plant"]), str(pr["relation"]), str(pr["other"]));
        }
        for b in data["beds"] {
            bed = add_bed(str(b["name"]), int(b["size"]));
            for pl in b["plantings"] {
                made = bed +>:Holds:+> Planting(
                    count=int(pl["count"]),
                    planted=date.fromisoformat(str(pl["planted"])),
                    watered=date.fromisoformat(str(pl["watered"])),
                );
                made +>:Of:+> find_plant(str(pl["plant"]));
            }
        }
    } except (KeyError, ValueError, TypeError, GardenError) as e {
        raise GardenError(f"{path} could not be read: {e}");
    }
}

impl save_garden(path: str) {
    plants: list[dict[str, any]] = [];
    for kind in all_plants() {
        plants.append({
            "name": kind.name,
            "water_every": kind.water_every,
            "harvest_after": kind.harvest_after,
        });
    }
    pairs: list[dict[str, any]] = [];
    for pr in all_pairs() {
        pairs.append({"plant": pr.helper, "relation": pr.relation, "other": pr.other});
    }
    beds: list[dict[str, any]] = [];
    for b in all_beds() {
        held: list[dict[str, any]] = [];
        for p in plantings_in(b) {
            held.append({
                "plant": plant_of(p).name,
                "count": p.count,
                "planted": p.planted.isoformat(),
                "watered": p.watered.isoformat(),
            });
        }
        beds.append({"name": b.name, "size": b.size, "plantings": held});
    }
    data: dict[str, any] = {"version": 1, "plants": plants, "pairs": pairs, "beds": beds};
    spare = path + ".tmp";
    with open(spare, "w", encoding="utf-8") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(spare, path);
}
