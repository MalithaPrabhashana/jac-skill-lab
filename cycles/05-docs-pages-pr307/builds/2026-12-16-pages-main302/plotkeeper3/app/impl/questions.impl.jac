impl Spread.begin with Root entry {
    for p in self.start {
        self.seen.add(jid(p));
    }
    visit self.start;
}

impl Spread.at_planting with Planting entry {
    kind = kind_of(here);
    helped = helps(kind);
    for other in plantings_in(bed_of(here)) {
        if kind_of(other) in helped and jid(other) not in self.seen {
            self.seen.add(jid(other));
            self.found.append(Link(planting=other, helper=kind.name));
            visit [other];
        }
    }
}

impl days_between(earlier: str, later: str) -> int {
    return (date.fromisoformat(later) - date.fromisoformat(earlier)).days;
}

impl needs_water(today: str) -> list[Due] {
    due: list[Due] = [];
    for b in beds() {
        for p in plantings_in(b) {
            kind = kind_of(p);
            late = days_between(p.watered, today) - kind.water_every;
            if late >= 0 and days_between(p.planted, today) >= 0 {
                due.append(
                    Due(
                        bed=b.name,
                        plant=kind.name,
                        count=p.count,
                        watered=p.watered,
                        days_late=late,
                    ),
                );
            }
        }
    }
    return due;
}

impl ready_to_harvest(today: str) -> list[Ready] {
    ready: list[Ready] = [];
    for b in beds() {
        for p in plantings_in(b) {
            kind = kind_of(p);
            over = days_between(p.planted, today) - kind.harvest_after;
            if over >= 0 {
                ready.append(
                    Ready(
                        bed=b.name,
                        plant=kind.name,
                        count=p.count,
                        planted=p.planted,
                        days_over=over,
                    ),
                );
            }
        }
    }
    return ready;
}

impl fits(bed_name: str) -> Fit {
    bed = find_bed(bed_name);
    there: list[Plant] = [];
    for p in plantings_in(bed) {
        k = kind_of(p);
        if k not in there {
            there.append(k);
        }
    }
    answer = Fit(bed=bed.name, room_left=bed.room - used(bed));
    for plant in plants() {
        bad = conflicts(plant, bed);
        if bad {
            answer.blocked.append(f"{plant.name} (harms or is harmed by {', '.join(bad)})");
            continue;
        }
        friends = [
            o.name
            for o in there
            if o != plant and (o in helps(plant) or o in helped_by(plant))
        ];
        answer.good.append(Candidate(plant=plant.name, friends=friends));
    }
    answer.good.sort(key=lambda (c: Candidate) -> int { -len(c.friends) });
    return answer;
}

impl affected(plant_name: str, bed_name: str) -> list[Link] {
    plant = find_plant(plant_name);
    start = plantings_of(plant);
    if bed_name {
        bed = find_bed(bed_name);
        start = [p for p in start if bed_of(p) == bed];
    }
    return (root spawn Spread(start=start)).found;
}
