impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise ValueError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl plant_key(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

impl Garden.beds -> list[Bed] {
    return [self ->:HasBed:->];
}

impl Garden.plants -> list[Plant] {
    return sorted([self ->:HasPlant:->], key=lambda (p: Plant) -> str { p.name });
}

impl Garden.plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in self.beds() {
        found.extend(b.plantings());
    }
    return found;
}

impl Garden.bed(name: str) -> Bed {
    wanted = plant_key(name);
    if wanted == "" {
        raise WrongName("a bed needs a name");
    }
    beds = self.beds();
    for b in beds {
        if plant_key(b.name) == wanted {
            return b;
        }
    }
    for b in beds {
        called = plant_key(b.name);
        if called == "bed " + wanted or "bed " + called == wanted {
            return b;
        }
    }
    known = ", ".join([b.name for b in beds]) or "none yet";
    raise WrongName(f"there is no bed called '{name}' (beds: {known})");
}

impl Garden.plant(name: str) -> Plant {
    wanted = plant_key(name);
    if wanted == "" {
        raise WrongName("a plant needs a name");
    }
    plants = self.plants();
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
        for p in plants {
            if p.name == t {
                return p;
            }
        }
    }
    for p in plants {
        if p.name + "s" == wanted or p.name + "es" == wanted {
            return p;
        }
    }
    known = ", ".join([p.name for p in plants]);
    raise WrongName(f"there is no plant called '{name}' (plants: {known})");
}

impl Garden.add_bed(name: str, room: int) -> Bed {
    clean = " ".join(name.split());
    if clean == "" {
        raise WrongName("a bed needs a name");
    }
    if room < 1 {
        raise Refused("a bed needs room for at least one plant");
    }
    for b in self.beds() {
        if plant_key(b.name) == plant_key(clean) {
            raise WrongName(f"there is already a bed called '{b.name}'");
        }
    }
    return self +>:HasBed:+> Bed(name=clean, room=room);
}

impl Garden.remove_bed(name: str) -> int {
    b = self.bed(name);
    plantings = b.plantings();
    for p in plantings {
        del p;
    }
    del b;
    return len(plantings);
}

impl Garden.add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    key = plant_key(name);
    if key == "" {
        raise WrongName("a plant needs a name");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("days between watering and days to harvest must be at least 1");
    }
    for p in self.plants() {
        if p.name == key {
            raise WrongName(f"there is already a plant called '{key}'");
        }
    }
    return self +>:HasPlant:+> Plant(
        name=key, water_every=water_every, harvest_after=harvest_after
    );
}

impl Garden.relate(first: str, kind: str, second: str) -> str {
    a = self.plant(first);
    b = self.plant(second);
    if a is b {
        raise Refused("a plant cannot help or harm itself");
    }
    how = kind.strip().lower();
    if how in ["help", "helps"] {
        if b in a.helps() {
            return f"{a.name} already helps {b.name}";
        }
        if b in a.harms() {
            raise Refused(f"{a.name} is already said to harm {b.name}");
        }
        a +>:Helps:+> b;
        return f"{a.name} now helps {b.name}";
    }
    if how in ["harm", "harms"] {
        if b in a.harms() {
            return f"{a.name} already harms {b.name}";
        }
        if b in a.helps() {
            raise Refused(f"{a.name} is already said to help {b.name}");
        }
        a +>:Harms:+> b;
        return f"{a.name} now harms {b.name}";
    }
    raise Refused(f"'{kind}' is neither 'helps' nor 'harms'");
}

impl Garden.conflicts(bed: Bed, plant: Plant) -> list[str] {
    found: list[str] = [];
    for there in sorted(
        {p.plant().name: p.plant() for p in bed.plantings()}.values(),
        key=lambda (q: Plant) -> str { q.name },
    ) {
        if there in plant.harms() {
            found.append(f"{plant.name} harms the {there.name} in {bed.name}");
        }
        if plant in there.harms() {
            found.append(f"the {there.name} in {bed.name} harms {plant.name}");
        }
    }
    return found;
}

impl Garden.put(
    bed_name: str, plant_name: str, count: int, on: date, force: bool = False
) -> Planting {
    b = self.bed(bed_name);
    p = self.plant(plant_name);
    if count < 1 {
        raise Refused("plant at least one");
    }
    if count > b.free() {
        raise Refused(
            f"{b.name} has room for {b.free()} more (it holds {b.used()} of {b.room}), not {count}"
        );
    }
    bad = self.conflicts(b, p);
    if bad and not force {
        raise Refused("; ".join(bad) + ": plant anyway with --force");
    }
    day = on.isoformat();
    for there in b.plantings() {
        if there.plant() is p and there.planted == day {
            there.count += count;
            return there;
        }
    }
    planting = Planting(count=count, planted=day, watered=day);
    b +>:Holds:+> planting;
    planting +>:Of:+> p;
    return planting;
}

impl Garden.take_out(bed_name: str, plant_name: str, count: int = 0) -> int {
    b = self.bed(bed_name);
    p = self.plant(plant_name);
    mine = [there for there in b.plantings() if there.plant() is p];
    if not mine {
        raise WrongName(f"there is no {p.name} in {b.name}");
    }
    have = sum([there.count for there in mine]);
    left = have if count <= 0 else count;
    if left > have {
        raise Refused(f"{b.name} has only {have} {p.name}, not {left}");
    }
    taken = 0;
    for there in sorted(mine, key=lambda (q: Planting) -> str { q.planted }, reverse=True) {
        if left == 0 {
            break;
        }
        if there.count <= left {
            left -= there.count;
            taken += there.count;
            del there;
        } else {
            there.count -= left;
            taken += left;
            left = 0;
        }
    }
    return taken;
}

impl Garden.record_watering(bed_name: str, plant_name: str, on: date) -> int {
    b = self.bed(bed_name);
    mine = b.plantings();
    if plant_name.strip() != "" {
        p = self.plant(plant_name);
        mine = [there for there in mine if there.plant() is p];
        if not mine {
            raise WrongName(f"there is no {p.name} in {b.name}");
        }
    }
    for there in mine {
        there.watered = on.isoformat();
    }
    return len(mine);
}

impl Garden.save {
    data = {
        "version": 1,
        "beds": [{"name": b.name, "room": b.room} for b in self.beds()],
        "plants": [
            {"name": p.name, "water_every": p.water_every, "harvest_after": p.harvest_after}
            for p in self.plants()
        ],
        "helps": [[p.name, q.name] for p in self.plants() for q in p.helps()],
        "harms": [[p.name, q.name] for p in self.plants() for q in p.harms()],
        "plantings": [
            {
                "bed": there.bed().name,
                "plant": there.plant().name,
                "count": there.count,
                "planted": there.planted,
                "watered": there.watered,
            }
            for there in self.plantings()
        ],
    };
    spare = self.path + ".tmp";
    with open(spare, "w") as f {
        f.write(json.dumps(data, indent=2) + "\n");
    }
    os.replace(spare, self.path);
}

impl Bed.plantings -> list[Planting] {
    return [self ->:Holds:->];
}

impl Bed.used -> int {
    return sum([p.count for p in self.plantings()]);
}

impl Bed.free -> int {
    return self.room - self.used();
}

impl Plant.helps -> list[Plant] {
    return [self ->:Helps:->];
}

impl Plant.harms -> list[Plant] {
    return [self ->:Harms:->];
}

impl Plant.helped_by -> list[Plant] {
    return [self <-:Helps:<-];
}

impl Plant.harmed_by -> list[Plant] {
    return [self <-:Harms:<-];
}

impl Planting.bed -> Bed {
    return [self <-:Holds:<-][0];
}

impl Planting.plant -> Plant {
    return [self ->:Of:->][0];
}

impl Planting.planted_on -> date {
    return date.fromisoformat(self.planted);
}

impl Planting.watered_on -> date {
    return date.fromisoformat(self.watered);
}

impl Planting.next_water -> date {
    return self.watered_on() + timedelta(days=self.plant().water_every);
}

impl Planting.harvest_on -> date {
    return self.planted_on() + timedelta(days=self.plant().harvest_after);
}

impl Planting.label -> str {
    return f"{self.count} {self.plant().name} in {self.bed().name}";
}

impl starter_garden(path: str) -> Garden {
    g = Garden(path=path);
    for (name, water, harvest) in STARTER_PLANTS {
        g.add_plant(name, water, harvest);
    }
    for (a, b) in STARTER_HELPS {
        g.relate(a, "helps", b);
    }
    for (a, b) in STARTER_HARMS {
        g.relate(a, "harms", b);
    }
    return g;
}

impl load_garden(folder: str = "") -> Garden {
    path = os.path.join(folder or os.getcwd(), GARDEN_FILE);
    if not os.path.exists(path) {
        return starter_garden(path);
    }
    with open(path) as f {
        text = f.read();
    }
    data: dict[str, any] = {};
    try {
        data = json.loads(text);
    } except ValueError as e {
        raise GardenError(f"{path} is not a garden file: {e}");
    }
    g = Garden(path=path);
    for b in data.get("beds", []) {
        g +>:HasBed:+> Bed(name=str(b["name"]), room=int(b["room"]));
    }
    for p in data.get("plants", []) {
        g +>:HasPlant:+> Plant(
            name=str(p["name"]),
            water_every=int(p["water_every"]),
            harvest_after=int(p["harvest_after"]),
        );
    }
    for pair in data.get("helps", []) {
        g.plant(str(pair[0])) +>:Helps:+> g.plant(str(pair[1]));
    }
    for pair in data.get("harms", []) {
        g.plant(str(pair[0])) +>:Harms:+> g.plant(str(pair[1]));
    }
    for t in data.get("plantings", []) {
        planting = Planting(
            count=int(t["count"]), planted=str(t["planted"]), watered=str(t["watered"])
        );
        g.bed(str(t["bed"])) +>:Holds:+> planting;
        planting +>:Of:+> g.plant(str(t["plant"]));
    }
    return g;
}
