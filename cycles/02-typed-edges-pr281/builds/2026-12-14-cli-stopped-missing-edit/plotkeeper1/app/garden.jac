"""The garden: beds, plants, how plants get on together, plantings, and the file they are kept in."""
import json;
import os;
import from datetime { date }

obj GardenError(Exception) {}

obj NeedsConfirming(GardenError) {}

node Bed {
    has name: str,
        room: int;
}

node Plant {
    has name: str,
        water_every: int,
        harvest_days: int;
}

node Planting {
    has id: int,
        count: int,
        planted: str,
        watered: str;
}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

glob next_id: int = 1;

glob changed: bool = False;

glob today_text: str = "";

glob STARTER_PLANTS: list[tuple[str, int, int]] = [
    ("basil", 2, 30),
    ("bean", 3, 60),
    ("cabbage", 3, 80),
    ("carrot", 3, 70),
    ("corn", 3, 85),
    ("cucumber", 2, 55),
    ("dill", 3, 50),
    ("fennel", 4, 90),
    ("garlic", 5, 180),
    ("lettuce", 2, 45),
    ("marigold", 4, 50),
    ("onion", 4, 100),
    ("pea", 3, 60),
    ("potato", 4, 90),
    ("radish", 2, 25),
    ("squash", 3, 60),
    ("tomato", 2, 75),
];

glob STARTER_RELATIONS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("marigold", "helps", "tomato"),
    ("tomato", "helps", "carrot"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "bean"),
    ("squash", "helps", "corn"),
    ("bean", "helps", "squash"),
    ("dill", "helps", "cabbage"),
    ("radish", "helps", "lettuce"),
    ("marigold", "helps", "bean"),
    ("garlic", "helps", "lettuce"),
    ("fennel", "harms", "tomato"),
    ("fennel", "harms", "bean"),
    ("onion", "harms", "bean"),
    ("onion", "harms", "pea"),
    ("garlic", "harms", "bean"),
    ("garlic", "harms", "pea"),
    ("potato", "harms", "tomato"),
    ("tomato", "harms", "potato"),
    ("dill", "harms", "carrot"),
    ("cucumber", "harms", "potato"),
];

def today -> date {
    if today_text {
        return date.fromisoformat(today_text);
    }
    return date.today();
}

def set_today(text: str) {
    today_text = text;
}

def day_text(text: str) -> str {
    if not text {
        return today().isoformat();
    }
    try {
        return date.fromisoformat(text).isoformat();
    } except ValueError {
        raise GardenError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

def clean(name: str) -> str {
    return " ".join(name.strip().lower().split());
}

def all_beds -> list[Bed] {
    return [root --> [?:Bed]];
}

def all_plants -> list[Plant] {
    return sorted([root --> [?:Plant]], key=lambda (p: Plant) -> str { p.name });
}

def plantings_in(bed: Bed) -> list[Planting] {
    return [bed ->:Holds:->];
}

def all_plantings -> list[Planting] {
    out: list[Planting] = [];
    for b in all_beds() {
        out.extend(plantings_in(b));
    }
    return out;
}

def plant_of(p: Planting) -> Plant {
    return [p ->:Grows:->][0];
}

def bed_of(p: Planting) -> Bed {
    return [p <-:Holds:<-][0];
}

def used(bed: Bed) -> int {
    total = 0;
    for p in plantings_in(bed) {
        total += p.count;
    }
    return total;
}

def lookup_bed(name: str) -> Bed | None {
    wanted = clean(name);
    for b in all_beds() {
        if clean(b.name) == wanted {
            return b;
        }
    }
    for b in all_beds() {
        if clean(b.name) == "bed " + wanted {
            return b;
        }
    }
    return None;
}

def find_bed(name: str) -> Bed {
    found = lookup_bed(name);
    if found is None {
        names = ", ".join([b.name for b in all_beds()]) or "none yet";
        raise GardenError(f"no bed named '{name}' (beds: {names})");
    }
    return found;
}

def lookup_plant(name: str) -> Plant | None {
    wanted = clean(name);
    tries = [wanted];
    if wanted.endswith("es") {
        tries.append(wanted[:-2]);
    }
    if wanted.endswith("s") {
        tries.append(wanted[:-1]);
    }
    for t in tries {
        for p in [root --> [?:Plant]] {
            if p.name == t {
                return p;
            }
        }
    }
    return None;
}

def find_plant(name: str) -> Plant {
    found = lookup_plant(name);
    if found is None {
        raise GardenError(
            f"no plant named '{name}' (plants: {', '.join([p.name for p in all_plants()])})"
        );
    }
    return found;
}

def find_planting(id: int) -> Planting {
    for p in all_plantings() {
        if p.id == id {
            return p;
        }
    }
    raise GardenError(f"no planting #{id}");
}

def helps_of(p: Plant) -> list[Plant] {
    return [p ->:Helps:->];
}

def harms_of(p: Plant) -> list[Plant] {
    return [p ->:Harms:->];
}

def helped_by(p: Plant) -> list[Plant] {
    return [p <-:Helps:<-];
}

def harmed_by(p: Plant) -> list[Plant] {
    return [p <-:Harms:<-];
}

def conflicts(plant: Plant, bed: Bed) -> list[str] {
    found: list[str] = [];
    for q in plantings_in(bed) {
        other = plant_of(q);
        if other in harms_of(plant) {
            line = f"{plant.name} harms the {other.name} in {bed.name}";
            if line not in found {
                found.append(line);
            }
        }
        if plant in harms_of(other) {
            line = f"the {other.name} in {bed.name} harms {plant.name}";
            if line not in found {
                found.append(line);
            }
        }
    }
    return found;
}

def add_bed(name: str, room: int) -> Bed {
    tidy = " ".join(name.split());
    if not tidy {
        raise GardenError("a bed needs a name");
    }
    if room < 1 {
        raise GardenError("a bed needs room for at least one plant");
    }
    for b in all_beds() {
        if clean(b.name) == clean(tidy) {
            raise GardenError(f"there is already a bed named '{b.name}'");
        }
    }
    changed = True;
    return root ++> Bed(name=tidy, room=room);
}

def remove_bed(name: str, with_plantings: bool) -> int {
    bed = find_bed(name);
    held = plantings_in(bed);
    if held and not with_plantings {
        raise GardenError(
            f"{bed.name} still holds {len(held)} planting(s): remove them first, or remove the bed with its plantings"
        );
    }
    for p in held {
        del p;
    }
    del bed;
    changed = True;
    return len(held);
}

def resize_bed(name: str, room: int) -> Bed {
    bed = find_bed(name);
    if room < used(bed) {
        raise GardenError(f"{bed.name} already holds {used(bed)} plants");
    }
    bed.room = room;
    changed = True;
    return bed;
}

def add_plant(name: str, water_every: int, harvest_days: int) -> Plant {
    tidy = clean(name);
    if not tidy {
        raise GardenError("a plant needs a name");
    }
    if water_every < 1 or harvest_days < 1 {
        raise GardenError("days between watering and days to harvest are at least 1");
    }
    for p in [root --> [?:Plant]] {
        if p.name == tidy {
            raise GardenError(f"there is already a plant named '{tidy}'");
        }
    }
    changed = True;
    return root ++> Plant(name=tidy, water_every=water_every, harvest_days=harvest_days);
}

def relate(first: str, kind: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if a.name == b.name {
        raise GardenError("a plant cannot help or harm itself");
    }
    if kind == "helps" {
        if b in helps_of(a) {
            return f"{a.name} already helps {b.name}";
        }
        a del ->:Harms:-> b;
        a +>:Helps:+> b;
    } elif kind == "harms" {
        if b in harms_of(a) {
            return f"{a.name} already harms {b.name}";
        }
        a del ->:Helps:-> b;
        a +>:Harms:+> b;
    } else {
        raise GardenError(f"'{kind}' is neither 'helps' nor 'harms'");
    }
    changed = True;
    return f"{a.name} {kind} {b.name}";
}

def unrelate(first: str, second: str) -> str {
    a = find_plant(first);
    b = find_plant(second);
    if not (b in helps_of(a) or b in harms_of(a)) {
        raise GardenError(f"{a.name} neither helps nor harms {b.name}");
    }
    a del ->:Helps:-> b;
    a del ->:Harms:-> b;
    changed = True;
    return f"{a.name} no longer helps or harms {b.name}";
}

def plant_in(plant_name: str, bed_name: str, count: int, on: str, anyway: bool) -> Planting {
    plant = find_plant(plant_name);
    bed = find_bed(bed_name);
    if count < 1 {
        raise GardenError("plant at least one");
    }
    left = bed.room - used(bed);
    if count > left {
        raise GardenError(f"{bed.name} has room for {left} more, not {count}");
    }
    planted = day_text(on);
    problems = conflicts(plant, bed);
    if problems and not anyway {
        raise NeedsConfirming("; ".join(problems));
    }
    p = Planting(id=next_id, count=count, planted=planted, watered=planted);
    next_id += 1;
    bed +>:Holds:+> p;
    p +>:Grows:+> plant;
    changed = True;
    return p;
}

def remove_planting(id: int, count: int) -> int {
    p = find_planting(id);
    if count < 0 {
        raise GardenError("remove at least one");
    }
    if count == 0 or count >= p.count {
        taken = p.count;
        del p;
        changed = True;
        return taken;
    }
    p.count -= count;
    changed = True;
    return count;
}

def water(ids: list[int], on: str) -> list[Planting] {
    day = day_text(on);
    done: list[Planting] = [find_planting(i) for i in ids];
    for p in done {
        if day > p.watered {
            p.watered = day;
        }
    }
    changed = True;
    return done;
}

def clear_garden {
    for b in all_beds() {
        for p in plantings_in(b) {
            del p;
        }
        del b;
    }
    for pl in [root --> [?:Plant]] {
        del pl;
    }
    next_id = 1;
    changed = False;
}

def seed_starter {
    for (name, every, days) in STARTER_PLANTS {
        root ++> Plant(name=name, water_every=every, harvest_days=days);
    }
    for (a, kind, b) in STARTER_RELATIONS {
        relate(a, kind, b);
    }
}

def load_garden(path: str) {
    clear_garden();
    if not os.path.exists(path) {
        seed_starter();
        changed = False;
        return;
    }
    try {
        with open(path) as f {
            text = f.read();
        }
        data = json.loads(text);
        for pl in data["plants"] {
            root ++> Plant(
                name=str(pl["name"]),
                water_every=int(pl["water_every"]),
                harvest_days=int(pl["harvest_days"]),
            );
        }
        for r in data["relations"] {
            relate(str(r["plant"]), str(r["kind"]), str(r["other"]));
        }
        for b in data["beds"] {
            bed = root ++> Bed(name=str(b["name"]), room=int(b["room"]));
            for p in b["plantings"] {
                planting = Planting(
                    id=int(p["id"]),
                    count=int(p["count"]),
                    planted=str(p["planted"]),
                    watered=str(p["watered"]),
                );
                bed +>:Holds:+> planting;
                planting +>:Grows:+> find_plant(str(p["plant"]));
            }
        }
        next_id = int(data["next_id"]);
    } except (KeyError, TypeError, ValueError, GardenError) as e {
        raise GardenError(f"{path} could not be read: {e}");
    }
    changed = False;
}

def garden_data -> dict[str, any] {
    relations: list[dict[str, str]] = [];
    for a in all_plants() {
        for h in helps_of(a) {
            relations.append({"plant": a.name, "kind": "helps", "other": h.name});
        }
        for h in harms_of(a) {
            relations.append({"plant": a.name, "kind": "harms", "other": h.name});
        }
    }
    beds: list[dict[str, any]] = [];
    for b in all_beds() {
        held: list[dict[str, any]] = [];
        for p in plantings_in(b) {
            held.append(
                {
                    "id": p.id,
                    "plant": plant_of(p).name,
                    "count": p.count,
                    "planted": p.planted,
                    "watered": p.watered,
                }
            );
        }
        beds.append({"name": b.name, "room": b.room, "plantings": held});
    }
    plants: list[dict[str, any]] = [];
    for pl in all_plants() {
        plants.append(
            {"name": pl.name, "water_every": pl.water_every, "harvest_days": pl.harvest_days}
        );
    }
    return {"next_id": next_id, "beds": beds, "plants": plants, "relations": relations};
}

def save_garden(path: str) {
    spare = path + ".tmp";
    with open(spare, "w") as f {
        f.write(json.dumps(garden_data(), indent=2) + "\n");
    }
    os.replace(spare, path);
    changed = False;
}
