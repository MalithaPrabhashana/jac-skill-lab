impl needs_water(on: date) -> list[Planting] {
    due = [pl for pl in all_plantings() if water_due(pl) <= on];
    return sorted(due, key=lambda (pl: Planting) -> str { water_due(pl).isoformat() });
}

impl ready_to_harvest(on: date) -> list[Planting] {
    ready = [pl for pl in all_plantings() if harvest_due(pl) <= on];
    return sorted(ready, key=lambda (pl: Planting) -> str { harvest_due(pl).isoformat() });
}

impl good_fits(bed: Bed) -> list[Fit] {
    found: list[Fit] = [];
    here_now = plants_in(bed);
    for p in plants() {
        if conflicts(p, bed) {
            continue;
        }
        fit = Fit(plant=p);
        for other in here_now {
            if helps(p, other) {
                fit.reasons.append(f"helps {other.name}");
            }
            if helps(other, p) {
                fit.reasons.append(f"helped by {other.name}");
            }
        }
        found.append(fit);
    }
    return sorted(
        found, key=lambda (f: Fit) -> tuple[int, str] { (-len(f.reasons), f.plant.name) }
    );
}

impl bad_fits(bed: Bed) -> list[Fit] {
    found: list[Fit] = [];
    for p in plants() {
        bad = conflicts(p, bed);
        if bad {
            found.append(Fit(plant=p, reasons=bad));
        }
    }
    return found;
}

impl affected_by(plant: Plant, bed: Bed | None = None) -> Affected {
    starts: list[Planting] = [];
    for pl in all_plantings() {
        if plant_of(pl) == plant and (bed is None or bed_of(pl) == bed) {
            starts.append(pl);
        }
    }
    return root spawn Affected(starts=starts);
}

impl Affected.begin with Root entry {
    for pl in self.starts {
        self.seen.add(jid(pl));
    }
    visit self.starts;
}

impl Affected.reach with Planting entry {
    if here not in self.starts {
        self.found.append(here);
    }
    giver = plant_of(here);
    for other in plantings_in(bed_of(here)) {
        key = jid(other);
        if key not in self.seen and helps(giver, plant_of(other)) {
            self.seen.add(key);
            self.helper[key] = giver.name;
            visit other;
        }
    }
}
