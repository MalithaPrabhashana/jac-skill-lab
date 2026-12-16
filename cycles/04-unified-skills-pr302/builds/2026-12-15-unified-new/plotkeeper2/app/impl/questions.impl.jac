impl days_after(day: str, n: int) -> str {
    return (date.fromisoformat(day) + timedelta(days=n)).isoformat();
}

impl water_due(p: Planting) -> str {
    last = p.watered if p.watered and p.watered > p.planted else p.planted;
    return days_after(last, plant_of(p).water_every);
}

impl harvest_day(p: Planting) -> str {
    return days_after(p.planted, plant_of(p).harvest_after);
}

impl needs_water(day: str) -> list[Planting] {
    return [p for p in all_plantings() if p.planted <= day and water_due(p) <= day];
}

impl ready(day: str) -> list[Planting] {
    return [p for p in all_plantings() if harvest_day(p) <= day];
}

impl soon(day: str, within: int) -> list[Planting] {
    last = days_after(day, within);
    return [p for p in all_plantings() if day < harvest_day(p) and harvest_day(p) <= last];
}

impl fits(bed_name: str) -> list[Fit] {
    bed = find_bed(bed_name);
    there = [plant_of(p) for p in plantings_in(bed)];
    good: list[Fit] = [];
    fine: list[Fit] = [];
    avoid: list[Fit] = [];
    for plant in plants() {
        bad = conflicts(plant, bed);
        if bad {
            hurts = sorted({o.name for o in there if harms(plant, o)});
            hurt_by = sorted({o.name for o in there if harms(o, plant)});
            why: list[str] = [];
            if hurts {
                why.append("harms " + ", ".join(hurts));
            }
            if hurt_by {
                why.append("is harmed by " + ", ".join(hurt_by));
            }
            avoid.append(Fit(plant=plant.name, verdict="avoid", why="; ".join(why)));
            continue;
        }
        reasons: list[str] = [];
        helped_by = sorted({o.name for o in there if helps(o, plant)});
        helping = sorted({o.name for o in there if helps(plant, o)});
        if helped_by {
            reasons.append("helped by " + ", ".join(helped_by));
        }
        if helping {
            reasons.append("helps " + ", ".join(helping));
        }
        if plant.name in [o.name for o in there] {
            reasons.append("already in this bed");
        }
        if helped_by or helping {
            good.append(Fit(plant=plant.name, verdict="good", why="; ".join(reasons)));
        } else {
            fine.append(Fit(plant=plant.name, verdict="fine", why="; ".join(reasons)));
        }
    }
    return good + fine + avoid;
}

impl Ripple.begin with Root entry {
    for s in self.starts {
        self.seen.add(s.id);
    }
    visit self.starts;
}

impl Ripple.spread with Planting entry {
    helped = [k.name for k in [plant_of(here) ->:Helps:->]];
    for other in plantings_in(bed_of(here)) {
        if other.id not in self.seen and plant_of(other).name in helped {
            self.seen.add(other.id);
            self.found.append(other);
            visit other;
        }
    }
}

impl removal_starts(plant_name: str, bed_name: str) -> list[Planting] {
    plant = find_plant(plant_name);
    chosen = [p for p in all_plantings() if plant_of(p).name == plant.name];
    where = "the garden";
    if bed_name.strip() {
        bed = find_bed(bed_name);
        chosen = [p for p in chosen if bed_of(p).name == bed.name];
        where = f"bed '{bed.name}'";
    }
    if not chosen {
        raise NotFound(f"there is no {plant.name} planted in {where}");
    }
    return chosen;
}

impl affected(plant_name: str, bed_name: str) -> list[Planting] {
    w = root spawn Ripple(starts=removal_starts(plant_name, bed_name));
    return w.found;
}
