impl Affected.begin with Root entry {
    visit self.starts;
}

impl Affected.at_planting with Planting entry {
    if jid(here) in self.seen {
        skip;
    }
    self.seen.add(jid(here));
    if plant_of(here) is not self.removing {
        self.found.append(here);
    }
    helped = helped_in_bed(here);
    for p in helped {
        if jid(p) not in self.via {
            self.via[jid(p)] = plant_of(here).name;
        }
    }
    visit helped;
}

impl water_due(p: Planting) -> date {
    return p.watered + timedelta(days=plant_of(p).water_days);
}

impl harvest_due(p: Planting) -> date {
    return p.planted + timedelta(days=plant_of(p).harvest_days);
}

impl needs_water(today: date) -> list[Planting] {
    due = [p for p in all_plantings() if water_due(p) <= today];
    return sorted(due, key=lambda (p: Planting) -> date { water_due(p) });
}

impl ready_to_harvest(today: date) -> list[Planting] {
    ready = [p for p in all_plantings() if harvest_due(p) <= today];
    return sorted(ready, key=lambda (p: Planting) -> date { harvest_due(p) });
}

impl describe_water(today: date) -> str {
    due = needs_water(today);
    if not due {
        if not all_plantings() {
            return "Nothing is planted, so nothing needs water.";
        }
        nxt = min([water_due(p) for p in all_plantings()]);
        return f"Nothing needs water today. Next watering is due {nxt.isoformat()}.";
    }
    lines = [f"Needs water today ({today.isoformat()}):"];
    for p in due {
        late = (today - water_due(p)).days;
        when = "due today" if late == 0 else f"{plural(late, 'day')} overdue";
        lines.append(
            f"  {p.count} {plant_of(p).name} in {bed_of(p).name}: last watered "
            f"{p.watered.isoformat()}, {when}",
        );
    }
    return "\n".join(lines);
}

impl describe_harvest(today: date) -> str {
    ready = ready_to_harvest(today);
    if not ready {
        if not all_plantings() {
            return "Nothing is planted, so nothing is ready to harvest.";
        }
        first = min(all_plantings(), key=lambda (p: Planting) -> date { harvest_due(p) });
        return f"Nothing is ready to harvest yet. The first will be the {plant_of(first).name} in "
            f"{bed_of(first).name}, on {harvest_due(first).isoformat()}.";
    }
    lines = [f"Ready to harvest ({today.isoformat()}):"];
    for p in ready {
        lines.append(
            f"  {p.count} {plant_of(p).name} in {bed_of(p).name}: planted {p.planted.isoformat()}, "
            f"ready since {harvest_due(p).isoformat()}",
        );
    }
    return "\n".join(lines);
}

impl friends_in(bed: Bed, newcomer: Plant) -> list[str] {
    found: list[str] = [];
    for p in plantings_in(bed) {
        there = plant_of(p);
        if there is newcomer {
            continue;
        }
        if helps(newcomer, there) {
            line = f"helps {there.name}";
            if line not in found {
                found.append(line);
            }
        }
        if helps(there, newcomer) {
            line = f"helped by {there.name}";
            if line not in found {
                found.append(line);
            }
        }
    }
    return found;
}

impl what_fits(bed_name: str) -> list[Fit] {
    bed = find_bed(bed_name);
    fits: list[Fit] = [];
    for plant in all_plants() {
        if not clashes(bed, plant) {
            fits.append(Fit(plant=plant.name, friends=friends_in(bed, plant)));
        }
    }
    return sorted(fits, key=lambda (f: Fit) -> int { -len(f.friends) });
}

impl kept_out(bed_name: str) -> list[str] {
    bed = find_bed(bed_name);
    lines: list[str] = [];
    for plant in all_plants() {
        trouble = clashes(bed, plant);
        if trouble {
            lines.append(f"{plant.name} ({'; '.join(trouble)})");
        }
    }
    return lines;
}

impl describe_fits(bed_name: str) -> str {
    bed = find_bed(bed_name);
    left = bed.room - room_used(bed);
    there = sorted({plant_of(p).name for p in plantings_in(bed)});
    lines = [
        f"{bed.name} holds {', '.join(there) or 'nothing yet'}, and has room for "
        f"{plural(left, 'more plant')}.",
    ];
    if left == 0 {
        lines[0] = f"{bed.name} holds {', '.join(there)}, and is full: nothing more fits until "
            f"something comes out.";
    }
    fits = what_fits(bed_name);
    good = [f"{f.plant} ({', '.join(f.friends)})" for f in fits if f.friends];
    fine = [f.plant for f in fits if not f.friends];
    if good {
        lines.append("Good companions: " + ", ".join(good));
    }
    if fine {
        lines.append("Also fine: " + ", ".join(fine));
    }
    out = kept_out(bed_name);
    if out {
        lines.append("Keep out: " + ", ".join(out));
    }
    return "\n".join(lines);
}

impl helped_in_bed(p: Planting) -> list[Planting] {
    mine = plant_of(p);
    return [
        other
        for other in plantings_in(bed_of(p))
        if other is not p and helps(mine, plant_of(other))
    ];
}

impl affected_by(plant_name: str, bed_name: str) -> Affected {
    plant = find_plant(plant_name);
    starts = [p for p in all_plantings() if plant_of(p) is plant];
    if bed_name {
        bed = find_bed(bed_name);
        starts = [p for p in starts if bed_of(p) is bed];
    }
    return root spawn Affected(removing=plant, starts=starts);
}

impl describe_affected(plant_name: str, bed_name: str) -> str {
    plant = find_plant(plant_name);
    walk = affected_by(plant_name, bed_name);
    place = f" from {find_bed(bed_name).name}" if bed_name else "";
    if not walk.starts {
        where = f" in {find_bed(bed_name).name}" if bed_name else " anywhere";
        return f"{plant.name} is not planted{where}, so removing it affects nothing.";
    }
    if not walk.found {
        return f"Removing {plant.name}{place} affects nothing: it helps no planting it shares a "
            f"bed with.";
    }
    lines = [f"Removing {plant.name}{place} would affect:"];
    for p in walk.found {
        lines.append(
            f"  {p.count} {plant_of(p).name} in {bed_of(p).name} (helped by {walk.via[jid(p)]})"
        );
    }
    return "\n".join(lines);
}

impl clashing_plants(bed_name: str) -> list[str] {
    bed = find_bed(bed_name);
    return [p.name for p in all_plants() if clashes(bed, p)];
}
