impl Affected.at_planting with Planting entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    self.seen.add(key);
    if key not in self.starts {
        self.found.append(here);
    }
    helped = [plant_of(here) ->:Helps:->];
    visit [x for x in [bed_of(here) ->:Holds:->] if plant_of(x) in helped];
}

impl days_after(day: str, n: int) -> str {
    return (date.fromisoformat(day) + timedelta(days=n)).isoformat();
}

impl needs_water(g: Garden, today: str) -> list[WaterDue] {
    day = check_date(today);
    out: list[WaterDue] = [];
    for b in [g --> [?:Bed]] {
        for x in [b ->:Holds:->] {
            p = plant_of(x);
            last = x.watered or x.planted;
            due = days_after(last, p.water_days);
            if due <= day {
                out.append(
                    WaterDue(
                        bed=b.name,
                        plant=p.name,
                        count=x.count,
                        last_watered=last,
                        due=due,
                        days_late=(date.fromisoformat(day) - date.fromisoformat(due)).days,
                    ),
                );
            }
        }
    }
    return out;
}

impl ready_to_harvest(g: Garden, today: str) -> list[HarvestDue] {
    day = check_date(today);
    out: list[HarvestDue] = [];
    for b in [g --> [?:Bed]] {
        for x in [b ->:Holds:->] {
            p = plant_of(x);
            ready = days_after(x.planted, p.harvest_days);
            if ready <= day {
                out.append(
                    HarvestDue(
                        bed=b.name, plant=p.name, count=x.count, planted=x.planted, ready_on=ready
                    ),
                );
            }
        }
    }
    return out;
}

impl what_fits(g: Garden, bed: str) -> BedFit {
    b = find_bed(g, bed);
    there = {plant_of(x).name: plant_of(x) for x in [b ->:Holds:->]};
    fit = BedFit(bed=b.name, room_left=b.room - used(b));
    for p in sorted([g --> [?:Plant]], key=lambda (p: Plant) -> str { p.name }) {
        if p.name in there {
            continue;
        }
        harm = harmed_neighbours(b, p);
        if harm {
            fit.bad.append(p.name + " (" + "; ".join(harm) + ")");
            continue;
        }
        why: list[str] = [];
        for q in there.values() {
            if q in [p ->:Helps:->] {
                why.append(f"{p.name} helps {q.name}");
            }
            if p in [q ->:Helps:->] {
                why.append(f"{q.name} helps {p.name}");
            }
        }
        if why {
            fit.good.append(p.name + " (" + ", ".join(why) + ")");
        } else {
            fit.neutral.append(p.name);
        }
    }
    return fit;
}

impl affected_by(g: Garden, plant_name: str, bed: str = "") -> list[PlantingView] {
    p = find_plant(g, plant_name);
    beds = [find_bed(g, bed)] if bed else [g --> [?:Bed]];
    starts: list[Planting] = [];
    for b in beds {
        starts.extend([x for x in [b ->:Holds:->] if plant_of(x) == p]);
    }
    w = Affected(starts={jid(x) for x in starts});
    for s in starts {
        s spawn w;
    }
    return [view(x) for x in w.found];
}
