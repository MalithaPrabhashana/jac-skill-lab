"""Questions about the garden: what needs water or picking, what fits a bed, and what removing a plant affects."""
import from datetime { date }

obj Due {
    has planting: Planting,
        days: int;
}

obj Choice {
    has plant: Plant,
        notes: list[str] = [];
}

obj BedFit {
    has bed: Bed,
        room_left: int,
        good: list[Choice] = [],
        fine: list[Choice] = [],
        avoid: list[Choice] = [];
}

obj Impact {
    has removed: list[Planting],
        affected: list[Planting],
        via: dict[int, int];
}

walker Affected {
    has starts: list[Planting],
        start_ids: set[int] = set(),
        seen: set[int] = set(),
        found: list[Planting] = [],
        via: dict[int, int] = {};

    can begin with Root entry {
        for s in self.starts {
            self.start_ids.add(s.id);
        }
        visit self.starts;
    }

    can at_planting with Planting entry {
        if here.id in self.seen {
            return;
        }
        self.seen.add(here.id);
        if here.id not in self.start_ids {
            self.found.append(here);
        }
        for q in helped_plantings(here) {
            if q.id not in self.seen and q.id not in self.via and q.id not in self.start_ids {
                self.via[q.id] = here.id;
            }
        }
        visit helped_plantings(here);
    }
}

def days_since(text: str, on: date) -> int {
    return (on - date.fromisoformat(text)).days;
}

def needs_water(on: date) -> list[Due] {
    out: list[Due] = [];
    for p in all_plantings() {
        late = days_since(p.watered, on) - plant_of(p).water_every;
        if late >= 0 {
            out.append(Due(planting=p, days=late));
        }
    }
    return out;
}

def ready_to_harvest(on: date) -> list[Due] {
    out: list[Due] = [];
    for p in all_plantings() {
        past = days_since(p.planted, on) - plant_of(p).harvest_days;
        if past >= 0 {
            out.append(Due(planting=p, days=past));
        }
    }
    return out;
}

def what_fits(bed_name: str) -> BedFit {
    bed = find_bed(bed_name);
    fit = BedFit(bed=bed, room_left=bed.room - used(bed));
    there = [plant_of(p) for p in plantings_in(bed)];
    for plant in all_plants() {
        bad = conflicts(plant, bed);
        if bad {
            fit.avoid.append(Choice(plant=plant, notes=bad));
            continue;
        }
        notes: list[str] = [];
        for other in there {
            if other in helps_of(plant) {
                line = f"helps the {other.name}";
                if line not in notes {
                    notes.append(line);
                }
            }
            if plant in helps_of(other) {
                line = f"is helped by the {other.name}";
                if line not in notes {
                    notes.append(line);
                }
            }
        }
        if notes {
            fit.good.append(Choice(plant=plant, notes=notes));
        } else {
            fit.fine.append(Choice(plant=plant));
        }
    }
    return fit;
}

def helped_plantings(p: Planting) -> list[Planting] {
    helped = helps_of(plant_of(p));
    return [q for q in plantings_in(bed_of(p)) if q.id != p.id and plant_of(q) in helped];
}

def affected_by(plant_name: str, bed_name: str) -> Impact {
    plant = find_plant(plant_name);
    starts: list[Planting] = [];
    if bed_name {
        bed = find_bed(bed_name);
        starts = [p for p in plantings_in(bed) if plant_of(p).name == plant.name];
        if not starts {
            raise GardenError(f"there is no {plant.name} in {bed.name}");
        }
    } else {
        starts = [p for p in all_plantings() if plant_of(p).name == plant.name];
        if not starts {
            raise GardenError(f"there is no {plant.name} planted");
        }
    }
    w = root spawn Affected(starts=starts);
    return Impact(removed=starts, affected=w.found, via=w.via);
}
