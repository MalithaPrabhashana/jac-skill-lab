impl Spread.at_planting with Planting entry {
    if here.id in self.seen {
        skip;
    }
    self.seen.append(here.id);
    if here.id not in self.starts {
        self.found.append(here);
    }
    visit [q for q in helped_by(here) if q.id not in self.seen];
}

impl helped_by(p: Planting) -> list[Planting] {
    mine = plant_of(p);
    return [q for q in plantings_in(bed_of(p)) if q.id != p.id and helps(mine, plant_of(q))];
}

impl needs_water -> list[Planting] {
    now = today();
    return [p for p in all_plantings() if water_due(p) <= now];
}

impl ready_to_harvest -> list[Planting] {
    now = today();
    return [p for p in all_plantings() if harvest_due(p) <= now];
}

impl water_text -> str {
    due = needs_water();
    if not due {
        return "Nothing needs water today.";
    }
    now = today();
    lines: list[str] = [];
    for p in due {
        late = (now - water_due(p)).days;
        when = "due today" if late == 0 else ("1 day late" if late == 1 else f"{late} days late");
        lines.append(f"{bed_of(p).name}: {describe(p)}, last watered {p.watered}, {when}");
    }
    return "\n".join(lines);
}

impl harvest_text -> str {
    ready = ready_to_harvest();
    if not ready {
        return "Nothing is ready to harvest today.";
    }
    return "\n".join([
        f"{bed_of(p).name}: {describe(p)}, ready since {harvest_due(p).isoformat()}"
        for p in ready
    ]);
}

impl fits_text(bed_name: str) -> str {
    bed = find_bed(bed_name);
    left = bed.room - used_room(bed);
    there = [plant_of(p) for p in plantings_in(bed)];
    lines = [f"{bed.name} has room for {left} more."];
    if left == 0 {
        return lines[0];
    }
    good: list[str] = [];
    fine: list[str] = [];
    bad: list[str] = [];
    for kind in all_plants() {
        clash = clashes_in(bed, kind);
        friends = sorted(set([o.name for o in there if helps(kind, o) or helps(o, kind)]));
        if clash {
            bad.append(f"{kind.name} (harms or is harmed by {', '.join(clash)})");
        } elif friends {
            good.append(f"{kind.name} (good with {', '.join(friends)})");
        } else {
            fine.append(kind.name);
        }
    }
    if good {
        lines.append("Good choices: " + "; ".join(good));
    }
    if fine {
        lines.append("Also fine: " + ", ".join(fine));
    }
    if bad {
        lines.append("Keep out: " + "; ".join(bad));
    }
    return "\n".join(lines);
}

impl affected(plant_name: str, bed_name: str) -> list[Planting] {
    kind = find_plant(plant_name);
    starts = all_plantings();
    if bed_name {
        bed = find_bed(bed_name);
        starts = plantings_in(bed);
    }
    starts = [p for p in starts if plant_of(p).name == kind.name];
    if not starts {
        where = f" in {find_bed(bed_name).name}" if bed_name else "";
        raise UnknownName(f"there is no {kind.name} planted{where}");
    }
    w = Spread(starts=[p.id for p in starts]);
    for s in starts {
        s spawn w;
    }
    return w.found;
}

impl affected_text(plant_name: str, bed_name: str) -> str {
    hit = affected(plant_name, bed_name);
    if not hit {
        return f"Removing {find_plant(plant_name).name} affects nothing else.";
    }
    lines = [f"Removing {find_plant(plant_name).name} affects:"];
    for p in hit {
        lines.append(f"  {bed_of(p).name}: {describe(p)}");
    }
    return "\n".join(lines);
}
