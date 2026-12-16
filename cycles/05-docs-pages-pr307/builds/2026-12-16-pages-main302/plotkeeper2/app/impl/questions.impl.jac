impl Ripple.begin with Root entry {
    for s in self.starts {
        self.seen.add(jid(s));
    }
    visit self.starts;
}

impl Ripple.spread with Planting entry {
    plant = plant_of(here);
    bed = bed_of(here);
    if jid(here) in self.helper {
        self.found.append(
            Affected(
                bed=bed.name,
                plant=plant.name,
                count=here.count,
                planted=here.planted,
                helped_by=self.helper[jid(here)],
            ),
        );
    }
    helped = [plant ->:Helps:->];
    nxt: list[Planting] = [];
    for q in plantings_in(bed) {
        if jid(q) not in self.seen and plant_of(q) in helped {
            self.seen.add(jid(q));
            self.helper[jid(q)] = plant.name;
            nxt.append(q);
        }
    }
    visit nxt;
}

impl day_of(text: str) -> date {
    return date.fromisoformat(text);
}

impl needs_water(today: date) -> list[Due] {
    out: list[Due] = [];
    for p in all_plantings() {
        plant = plant_of(p);
        due = day_of(p.watered) + timedelta(days=plant.water_every);
        if due <= today {
            out.append(
                Due(
                    bed=bed_of(p).name,
                    plant=plant.name,
                    count=p.count,
                    watered=p.watered,
                    days_late=(today - due).days,
                ),
            );
        }
    }
    return out;
}

impl ready_to_harvest(today: date) -> list[Ready] {
    out: list[Ready] = [];
    for p in all_plantings() {
        plant = plant_of(p);
        ready = day_of(p.planted) + timedelta(days=plant.harvest_after);
        if ready <= today {
            out.append(
                Ready(
                    bed=bed_of(p).name,
                    plant=plant.name,
                    count=p.count,
                    planted=p.planted,
                    days_ready=(today - ready).days,
                ),
            );
        }
    }
    return out;
}

impl what_fits(bed_name: str) -> BedAdvice {
    bed = find_bed(bed_name);
    there = sorted(
        {plant_of(p).name: plant_of(p) for p in plantings_in(bed)}.values(),
        key=lambda (p: Plant) -> str { p.name },
    );
    advice = BedAdvice(bed=bed.name, room_left=room_left(bed));
    for cand in all_plants() {
        harm = conflicts(cand, bed);
        if harm {
            advice.avoid.append(Choice(plant=cand.name, why="; ".join(harm)));
            continue;
        }
        reasons: list[str] = [];
        for other in there {
            if other == cand {
                continue;
            }
            if helps(cand, other) {
                reasons.append(f"helps the {other.name}");
            }
            if helps(other, cand) {
                reasons.append(f"is helped by the {other.name}");
            }
        }
        if reasons {
            advice.good.append(Choice(plant=cand.name, why=", ".join(reasons)));
        } else {
            advice.fine.append(cand.name);
        }
    }
    return advice;
}

impl removal_affects(plant_name: str, bed_name: str = "") -> list[Affected] {
    plant = find_plant(plant_name);
    starts = plantings_of(plant);
    if bed_name.strip() != "" {
        bed = find_bed(bed_name);
        starts = [p for p in starts if bed_of(p) == bed];
        if not starts {
            raise NoSuchName(f"{bed.name} has no {plant.name}");
        }
    }
    w = root spawn Ripple(starts=starts);
    return w.found;
}
