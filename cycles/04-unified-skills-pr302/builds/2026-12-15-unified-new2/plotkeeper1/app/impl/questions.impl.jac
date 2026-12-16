impl needs_water(day: date) -> list[WaterDue] {
    due: list[WaterDue] = [];
    for bed in all_beds() {
        for p in plantings_in(bed) {
            if date.fromisoformat(p.planted) > day {
                continue;
            }
            plant = plant_of(p);
            next_time = date.fromisoformat(p.watered) + timedelta(days=plant.water_every);
            late = (day - next_time).days;
            if late >= 0 {
                due.append(
                    WaterDue(
                        bed=bed.name, plant=plant.name, count=p.count, last=p.watered, late=late
                    ),
                );
            }
        }
    }
    return sorted(due, key=lambda (w: WaterDue) -> int { -w.late });
}

impl ready_to_harvest(day: date) -> list[Ripe] {
    ripe: list[Ripe] = [];
    for bed in all_beds() {
        for p in plantings_in(bed) {
            plant = plant_of(p);
            ready = date.fromisoformat(p.planted) + timedelta(days=plant.harvest_after);
            over = (day - ready).days;
            if over >= 0 {
                ripe.append(
                    Ripe(
                        bed=bed.name,
                        plant=plant.name,
                        count=p.count,
                        planted=p.planted,
                        ready=ready.isoformat(),
                        over=over,
                    ),
                );
            }
        }
    }
    return sorted(ripe, key=lambda (r: Ripe) -> int { -r.over });
}

impl room_in(bed_name: str) -> int {
    bed = find_bed(bed_name);
    return bed.size - used(bed);
}

impl fits(bed_name: str) -> list[Fit] {
    bed = find_bed(bed_name);
    room = bed.size - used(bed);
    if room <= 0 {
        return [];
    }
    there = [plant_of(p) for p in plantings_in(bed)];
    good: list[Fit] = [];
    for plant in all_plants() {
        if len(conflicts(bed, plant)) > 0 {
            continue;
        }
        friends: list[str] = [];
        for other in there {
            if (helps(plant, other) or helps(other, plant))
                and other.name not in friends
                and other.name != plant.name
            {
                friends.append(other.name);
            }
        }
        good.append(Fit(plant=plant.name, friends=friends, room=room));
    }
    return sorted(good, key=lambda (f: Fit) -> int { -len(f.friends) });
}

impl affected(plant_name: str, bed_name: str = "") -> list[Affected] {
    plant = find_plant(plant_name);
    starts: list[Planting] = [];
    beds = all_beds() if bed_name.strip() == "" else [find_bed(bed_name)];
    for bed in beds {
        for p in plantings_in(bed) {
            if plant_of(p).name == plant.name {
                starts.append(p);
            }
        }
    }
    if bed_name.strip() != "" and len(starts) == 0 {
        raise WrongName(f"there is no {plant.name} in {beds[0].name}");
    }
    if len(starts) == 0 {
        return [];
    }
    w = root spawn Spread(gone=plant.name, starts=starts);
    return w.found;
}

impl Spread.begin with Root entry {
    for p in self.starts {
        self.seen.add(jid(p));
    }
    visit self.starts;
}

impl Spread.reach with Planting entry {
    bed = bed_of(here);
    mine = plant_of(here);
    for other in plantings_in(bed) {
        key = jid(other);
        if key in self.seen {
            continue;
        }
        kind = plant_of(other);
        if kind.name == self.gone or not helps(mine, kind) {
            continue;
        }
        self.seen.add(key);
        self.found.append(
            Affected(bed=bed.name, plant=kind.name, count=other.count, via=mine.name)
        );
        visit other;
    }
}
