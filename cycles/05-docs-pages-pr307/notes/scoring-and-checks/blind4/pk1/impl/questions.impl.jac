impl Spread.begin with Root entry {
    for s in self.starts {
        self.seen.add(jid(s));
    }
    visit self.starts;
}

impl Spread.step with Planting entry {
    helped = [plant_of(here) ->:Helps:->];
    for there in plantings_in(bed_of(here)) {
        if jid(there) in self.seen {
            continue;
        }
        if plant_of(there) in helped {
            self.seen.add(jid(there));
            self.found.append(there);
            visit there;
        }
    }
}

impl all_plantings -> list[Planting] {
    return [there for b in beds() for there in plantings_in(b)];
}

impl needs_water -> list[Planting] {
    today = date.fromisoformat(today_iso());
    return [
        there
        for there in all_plantings()
        if due_on(there.watered, plant_of(there).water_every) <= today
    ];
}

impl ready_to_harvest -> list[Planting] {
    today = date.fromisoformat(today_iso());
    return [
        there
        for there in all_plantings()
        if due_on(there.planted, plant_of(there).harvest_after) <= today
    ];
}

impl what_fits(bed_name: str) -> Advice {
    b = find_bed(bed_name);
    good: list[str] = [];
    fine: list[str] = [];
    bad: list[str] = [];
    there_now: list[Plant] = [];
    for there in plantings_in(b) {
        p = plant_of(there);
        if p not in there_now {
            there_now.append(p);
        }
    }
    for p in sorted(plants(), key=lambda (q: Plant) -> str { q.name }) {
        clash = conflicts(b, p);
        if clash {
            bad.append(f"{p.name} ({'; '.join(clash)})");
            continue;
        }
        why: list[str] = [];
        for other in there_now {
            if other is p {
                continue;
            }
            if helps(p, other) {
                why.append(f"helps {other.name}");
            }
            if helps(other, p) {
                why.append(f"helped by {other.name}");
            }
        }
        if why {
            good.append(f"{p.name} ({', '.join(why)})");
        } else {
            fine.append(p.name);
        }
    }
    return Advice(bed=b.name, room_left=b.room - used(b), good=good, fine=fine, bad=bad);
}

impl removing(plant_name: str, bed_name: str) -> list[Planting] {
    p = find_plant(plant_name);
    starts: list[Planting] = [];
    if bed_name != "" {
        b = find_bed(bed_name);
        starts = [there for there in plantings_in(b) if plant_of(there) is p];
        if not starts {
            raise WrongName(f"there is no {p.name} in {b.name}");
        }
    } else {
        starts = [there for there in all_plantings() if plant_of(there) is p];
    }
    if not starts {
        return [];
    }
    w = root spawn Spread(starts=starts);
    return w.found;
}
