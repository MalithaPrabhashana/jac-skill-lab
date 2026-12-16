impl Affected.begin with Root entry {
    for s in self.starts {
        self.seen.add(jid(s));
    }
    visit self.starts;
}

impl Affected.spread with Planting entry {
    giver = plant_of(here);
    for other in plantings_in(bed_of(here)) {
        if jid(other) not in self.seen and helps(giver, plant_of(other)) {
            self.seen.add(jid(other));
            self.found.append(other);
            visit other;
        }
    }
}

impl water_due(p: Planting) -> str {
    return day_after(p.watered, plant_of(p).water_every);
}

impl harvest_due(p: Planting) -> str {
    return day_after(p.planted, plant_of(p).harvest_days);
}

impl needs_water(on: str = "") -> list[Planting] {
    day = check_day(on);
    return [p for p in all_plantings() if water_due(p) <= day];
}

impl ready_to_harvest(on: str = "") -> list[Planting] {
    day = check_day(on);
    return [p for p in all_plantings() if harvest_due(p) <= day];
}

impl fits_in(bed_name: str) -> BedFit {
    bed = find_bed(bed_name);
    found = BedFit(bed=bed.name, free=free(bed));
    there = {plant_of(p).name: plant_of(p) for p in plantings_in(bed)};
    for candidate in plants() {
        clashes = clashes_with(candidate, bed);
        if clashes {
            found.kept_out.append(f"{candidate.name} ({'; '.join(clashes)})");
            continue;
        }
        fit = Fit(plant=candidate.name);
        for (called, neighbour) in sorted(there.items()) {
            if neighbour != candidate and helps(candidate, neighbour) {
                fit.helps.append(called);
            }
            if neighbour != candidate and helps(neighbour, candidate) {
                fit.helped_by.append(called);
            }
        }
        found.fits.append(fit);
    }
    found.fits = sorted(
        found.fits,
        key=lambda (f: Fit) -> tuple[int, str] { (-(len(f.helps) + len(f.helped_by)), f.plant) },
    );
    return found;
}

impl companions_of(plant_name: str) -> Companions {
    plant = find_plant(plant_name);
    found = Companions(plant=plant.name);
    for other in plants() {
        if other == plant {
            continue;
        }
        if harms(plant, other) or harms(other, plant) {
            found.keep_away.append(other.name);
            continue;
        }
        if helps(plant, other) {
            found.helps.append(other.name);
        }
        if helps(other, plant) {
            found.helped_by.append(other.name);
        }
    }
    return found;
}

impl affected_by(plant_name: str, bed_name: str = "") -> list[Planting] {
    plant = find_plant(plant_name);
    starts = [p for p in all_plantings() if plant_of(p) == plant];
    if bed_name != "" {
        bed = find_bed(bed_name);
        starts = [p for p in starts if bed_of(p) == bed];
        if not starts {
            raise UnknownName(f"there is no {plant.name} in {bed.name}");
        }
    }
    walk = root spawn Affected(starts=starts);
    return walk.found;
}
