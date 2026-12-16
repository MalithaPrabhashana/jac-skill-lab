impl Plant.helps -> list[Plant] {
    return [self ->:Helps:->];
}

impl Bed.plantings -> list[Planting] {
    return [self ->:Holds:->];
}

impl Planting.kind -> Plant {
    return [self ->:Of:->][0];
}

impl Planting.bed -> Bed {
    return [self <-:Holds:<-][0];
}

impl Garden.beds -> list[Bed] {
    return [self --> [?:Bed]];
}

impl Garden.plants -> list[Plant] {
    return [self --> [?:Plant]];
}

impl Garden.plantings -> list[Planting] {
    found: list[Planting] = [];
    for b in self.beds() {
        found.extend([b ->:Holds:->]);
    }
    return sorted(found, key=lambda (p: Planting) -> int { p.id });
}

impl Garden.find_bed(name: str) -> Bed {
    wanted = " ".join(name.lower().split());
    tries = [wanted];
    if wanted.isdigit() {
        tries.append("bed " + wanted);
    }
    if wanted.startswith("bed ") {
        tries.append(wanted[4:].strip());
    }
    for t in tries {
        for b in self.beds() {
            if b.name.lower() == t {
                return b;
            }
        }
    }
    raise UnknownName(f"There is no bed named '{name}'.");
}

impl Garden.find_plant(name: str) -> Plant {
    wanted = " ".join(name.lower().split());
    tries = [wanted];
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        for p in self.plants() {
            if p.name.lower() == t {
                return p;
            }
        }
    }
    raise UnknownName(f"There is no plant named '{name}'.");
}

impl Garden.find_planting(id: int) -> Planting {
    for p in self.plantings() {
        if p.id == id {
            return p;
        }
    }
    raise UnknownName(f"There is no planting #{id}.");
}

impl Garden.used(bed: Bed) -> int {
    return sum([p.count for p in [bed ->:Holds:->]]);
}

impl Garden.add_bed(name: str, size: int) -> Bed {
    clean = " ".join(name.split());
    if not clean {
        raise Refused("A bed needs a name.");
    }
    if size < 1 {
        raise Refused("A bed needs room for at least one plant.");
    }
    for b in self.beds() {
        if b.name.lower() == clean.lower() {
            raise Refused(f"There is already a bed named '{b.name}'.");
        }
    }
    return self ++> Bed(name=clean, size=size);
}

impl Garden.remove_bed(name: str) -> list[Planting] {
    bed = self.find_bed(name);
    gone: list[Planting] = [bed ->:Holds:->];
    for p in gone {
        del p;
    }
    del bed;
    return gone;
}

impl Garden.add_plant(name: str, water_every: int, harvest_after: int) -> Plant {
    clean = " ".join(name.lower().split());
    if not clean {
        raise Refused("A plant needs a name.");
    }
    if water_every < 1 or harvest_after < 1 {
        raise Refused("Days between watering and days to harvest must be at least 1.");
    }
    for p in self.plants() {
        if p.name == clean {
            raise Refused(f"There is already a plant named '{clean}'.");
        }
    }
    return self ++> Plant(name=clean, water_every=water_every, harvest_after=harvest_after);
}

impl Garden.relation(first: Plant, second: Plant) -> Relation | None {
    if second in [first ->:Helps:->] {
        return Relation.HELPS;
    }
    if second in [first ->:Harms:->] {
        return Relation.HARMS;
    }
    return None;
}

impl Garden.add_pair(first: str, second: str, relation: Relation) -> Pair {
    a = self.find_plant(first);
    b = self.find_plant(second);
    if a is b {
        raise Refused("A pair needs two different plants.");
    }
    known = self.relation(a, b);
    if known is not None {
        raise Refused(
            f"{a.name} and {b.name} are already a pair: {a.name} "
            f"{"helps" if known == Relation.HELPS else "harms"} {b.name}.",
        );
    }
    if relation == Relation.HELPS {
        a +>:Helps:+> b;
        b +>:Helps:+> a;
    } else {
        a +>:Harms:+> b;
        b +>:Harms:+> a;
    }
    return Pair(first=a.name, second=b.name, relation=relation);
}

impl Garden.pairs -> list[Pair] {
    found: list[Pair] = [];
    for a in self.plants() {
        for b in [a ->:Helps:->] {
            if a.name < b.name {
                found.append(Pair(first=a.name, second=b.name, relation=Relation.HELPS));
            }
        }
        for b in [a ->:Harms:->] {
            if a.name < b.name {
                found.append(Pair(first=a.name, second=b.name, relation=Relation.HARMS));
            }
        }
    }
    return sorted(
        found, key=lambda (p: Pair) -> str { p.relation.value + " " + p.first + " " + p.second }
    );
}

impl Garden.clashes(kind: Plant, bed: Bed) -> list[Plant] {
    harmed = [kind ->:Harms:->];
    found: list[Plant] = [];
    for p in [bed ->:Holds:->] {
        other = p.kind();
        if other in harmed and other not in found {
            found.append(other);
        }
    }
    return found;
}

impl Garden.put(kind: Plant, bed: Bed, count: int, planted: date, confirmed: bool) -> Planting {
    if count < 1 {
        raise Refused("Plant at least one.");
    }
    room = bed.size - self.used(bed);
    if count > room {
        raise Refused(
            f"{bed.name} has room for {room} more plant{'' if room == 1 else 's'}, not {count}."
        );
    }
    clashing = self.clashes(kind, bed);
    if clashing and not confirmed {
        names = ", ".join([c.name for c in clashing]);
        raise Clash(
            f"{kind.name} and {names} harm each other, and {names} "
            f"{'is' if len(clashing) == 1 else 'are'} already in {bed.name}.",
        );
    }
    planting = bed +>:Holds:+> Planting(id=self.next_id, count=count, planted=planted);
    planting +>:Of:+> kind;
    self.next_id += 1;
    return planting;
}

impl Garden.take_out(id: int) -> Planting {
    planting = self.find_planting(id);
    gone = Planting(
        id=planting.id, count=planting.count, planted=planting.planted, watered=planting.watered
    );
    del planting;
    return gone;
}

impl Garden.water(planting: Planting, day: date) {
    planting.watered = day;
}

impl Garden.to_json -> dict[str, any] {
    beds: list[any] = [{"name": b.name, "size": b.size} for b in self.beds()];
    plants: list[any] = [
        {"name": p.name, "water_every": p.water_every, "harvest_after": p.harvest_after}
        for p in self.plants()
    ];
    pairs: list[any] = [
        {"first": p.first, "second": p.second, "relation": p.relation.value}
        for p in self.pairs()
    ];
    plantings: list[any] = [];
    for p in self.plantings() {
        watered = p.watered;
        plantings.append({
            "id": p.id,
            "plant": p.kind().name,
            "bed": p.bed().name,
            "count": p.count,
            "planted": p.planted.isoformat(),
            "watered": watered.isoformat() if watered is not None else None,
        });
    }
    return {
        "version": 1,
        "next_id": self.next_id,
        "beds": beds,
        "plants": plants,
        "pairs": pairs,
        "plantings": plantings,
    };
}

impl Garden.save(path: str) {
    text = json.dumps(self.to_json(), indent=2);
    partial = path + ".partial";
    with open(partial, "w") as f {
        f.write(text + "\n");
    }
    os.replace(partial, path);
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise Refused(f"'{text}' is not a date; write it as YYYY-MM-DD.");
    }
}

impl starter_garden -> Garden {
    g = Garden();
    kinds = [
        ("tomato", 2, 70),
        ("basil", 2, 30),
        ("pepper", 3, 75),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("garlic", 5, 240),
        ("lettuce", 2, 45),
        ("radish", 2, 25),
        ("spinach", 2, 40),
        ("cucumber", 2, 55),
        ("dill", 3, 40),
        ("bean", 3, 60),
        ("pea", 3, 60),
        ("corn", 3, 80),
        ("squash", 3, 60),
        ("potato", 4, 90),
        ("cabbage", 3, 80),
        ("marigold", 4, 50),
    ];
    for (name, water_every, harvest_after) in kinds {
        g.add_plant(name, water_every, harvest_after);
    }
    helps = [
        ("tomato", "basil"),
        ("tomato", "marigold"),
        ("tomato", "carrot"),
        ("pepper", "basil"),
        ("carrot", "onion"),
        ("carrot", "pea"),
        ("carrot", "lettuce"),
        ("lettuce", "radish"),
        ("spinach", "radish"),
        ("bean", "corn"),
        ("corn", "squash"),
        ("bean", "squash"),
        ("cucumber", "dill"),
        ("cabbage", "dill"),
    ];
    for (a, b) in helps {
        g.add_pair(a, b, Relation.HELPS);
    }
    harms = [
        ("tomato", "potato"),
        ("tomato", "cabbage"),
        ("tomato", "corn"),
        ("bean", "onion"),
        ("bean", "garlic"),
        ("pea", "onion"),
        ("pea", "garlic"),
        ("cucumber", "potato"),
        ("squash", "potato"),
        ("carrot", "dill"),
    ];
    for (a, b) in harms {
        g.add_pair(a, b, Relation.HARMS);
    }
    return g;
}

impl garden_from_json(data: dict[str, any]) -> Garden {
    g = Garden(next_id=int(data.get("next_id", 1)));
    for b in data.get("beds", []) {
        g.add_bed(str(b["name"]), int(b["size"]));
    }
    for p in data.get("plants", []) {
        g.add_plant(str(p["name"]), int(p["water_every"]), int(p["harvest_after"]));
    }
    for p in data.get("pairs", []) {
        g.add_pair(str(p["first"]), str(p["second"]), Relation(str(p["relation"])));
    }
    for p in data.get("plantings", []) {
        bed = g.find_bed(str(p["bed"]));
        planting = bed +>:Holds:+> Planting(
            id=int(p["id"]), count=int(p["count"]), planted=date.fromisoformat(str(p["planted"]))
        );
        planting +>:Of:+> g.find_plant(str(p["plant"]));
        watered = p.get("watered");
        if watered is not None {
            planting.watered = date.fromisoformat(str(watered));
        }
        g.next_id = max(g.next_id, planting.id + 1);
    }
    return g;
}

impl load_garden(path: str) -> Garden {
    if not os.path.exists(path) {
        return starter_garden();
    }
    try {
        with open(path) as f {
            data = json.load(f);
        }
        return garden_from_json(data);
    } except (ValueError, KeyError, TypeError) as e {
        raise Refused(f"{path} could not be read as a garden: {e}");
    }
}
