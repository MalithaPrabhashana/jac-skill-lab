impl Affected.from_plant with Plant entry {
    starts: list[Planting] = [];
    for pl in [here <-:Grows:<-] {
        if not self.bed_name or bed_of(pl).name == self.bed_name {
            starts.append(pl);
        }
    }
    for pl in starts {
        self.seen.add(jid(pl));
    }
    visit starts;
}

impl Affected.spread with Planting entry {
    self.seen.add(jid(here));
    b = bed_of(here);
    helper = plant_of(here);
    reached: list[Planting] = [];
    for helped in [helper ->:Helps:->] {
        for pl in [helped <-:Grows:<-] {
            if jid(bed_of(pl)) == jid(b) and jid(pl) not in self.seen {
                self.seen.add(jid(pl));
                self.found.append(pl);
                self.via[pl.num] = f"{helper.name} #{here.num}";
                reached.append(pl);
            }
        }
    }
    visit reached;
}

impl needs_water(on: date) -> list[Planting] {
    return [pl for pl in plantings() if next_water(pl) <= on];
}

impl ready_to_harvest(on: date) -> list[Planting] {
    return [pl for pl in plantings() if harvest_day(pl) <= on];
}

impl advise(bed_name: str) -> BedAdvice {
    b = find_bed(bed_name);
    there = [plant_of(pl) for pl in plantings_in(b)];
    advice = BedAdvice(bed=b.name, room=room_left(b));
    for p in plants() {
        fit = Fit(plant=p.name, foes=clashes(p, b));
        for other in there {
            if (helps(p, other) or helps(other, p))
                and other.name not in fit.friends
                and other.name != p.name
            {
                fit.friends.append(other.name);
            }
        }
        if fit.foes {
            advice.bad.append(fit);
        } elif fit.friends {
            advice.good.append(fit);
        } else {
            advice.fine.append(fit);
        }
    }
    return advice;
}

impl affected_by(name: str, bed_name: str = "") -> Affected {
    only = "";
    if bed_name {
        only = find_bed(bed_name).name;
    }
    if name.strip().lstrip("#").isdigit() {
        start = find_planting(int(name.strip().lstrip("#")));
        w = Affected(bed_name=only);
        return start spawn w;
    }
    return find_plant(name) spawn Affected(bed_name=only);
}
