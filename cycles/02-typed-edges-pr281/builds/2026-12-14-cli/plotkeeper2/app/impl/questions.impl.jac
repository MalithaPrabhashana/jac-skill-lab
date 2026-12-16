impl water_due(p: Planting) -> date {
    watered = p.watered;
    last = watered if watered is not None else p.planted;
    return last + timedelta(days=p.kind().water_every);
}

impl harvest_due(p: Planting) -> date {
    return p.planted + timedelta(days=p.kind().harvest_after);
}

impl needs_water(g: Garden, today: date) -> list[Planting] {
    return [p for p in g.plantings() if water_due(p) <= today];
}

impl ready_to_harvest(g: Garden, today: date) -> list[Planting] {
    return [p for p in g.plantings() if harvest_due(p) <= today];
}

impl what_fits(g: Garden, bed: Bed) -> list[Fit] {
    there = [p.kind() for p in bed.plantings()];
    fits: list[Fit] = [];
    for kind in g.plants() {
        fit = Fit(plant=kind);
        for other in there {
            relation = g.relation(kind, other);
            if relation == Relation.HELPS and other.name not in fit.friends {
                fit.friends.append(other.name);
            } elif relation == Relation.HARMS and other.name not in fit.foes {
                fit.foes.append(other.name);
            }
        }
        fits.append(fit);
    }
    return sorted(
        fits,
        key=lambda (f: Fit) -> tuple[int, int, str] {
            (len(f.foes), -len(f.friends), f.plant.name)
        },
    );
}

impl affected_by_removing(g: Garden, starts: list[Planting]) -> Affected {
    return g spawn Affected(starts=starts);
}

impl Affected.begin with Garden entry {
    for p in self.starts {
        self.seen.add(p.id);
    }
    visit self.starts;
}

impl Affected.reach with Planting entry {
    helper = here.kind();
    helped = helper.helps();
    for other in here.bed().plantings() {
        if other.id not in self.seen and other.kind() in helped {
            self.seen.add(other.id);
            self.found.append(other);
            self.helper[other.id] = helper.name;
            visit other;
        }
    }
}
