impl show_planting(p: Planting) -> str {
    return f"{p.count} {kind_of(p).name} (planted {p.planted}, last watered {p.watered})";
}

impl show_beds -> str {
    all_beds = beds();
    if not all_beds {
        return "No beds yet. Add one with: plotkeeper add-bed NAME ROOM";
    }
    lines: list[str] = [];
    for b in all_beds {
        lines.append(f"{b.name}: {used(b)} of {b.room} places used");
        for p in plantings_in(b) {
            lines.append("  " + show_planting(p));
        }
        if not plantings_in(b) {
            lines.append("  (empty)");
        }
    }
    return "\n".join(lines);
}

impl show_plants -> str {
    lines = ["plant        water every  harvest after"];
    for p in plants() {
        lines.append(f"{p.name:<12} {p.water_every:>4} days    {p.harvest_after:>4} days");
    }
    return "\n".join(lines);
}

impl show_pairs(plant_name: str) -> str {
    lines: list[str] = [];
    if plant_name {
        p = find_plant(plant_name);
        good = sorted(set([o.name for o in helps(p) + helped_by(p)]));
        lines.append(f"{p.name} helps: {', '.join([o.name for o in helps(p)]) or 'nothing'}");
        lines.append(
            f"{p.name} is helped by: {', '.join([o.name for o in helped_by(p)]) or 'nothing'}"
        );
        lines.append(
            f"{p.name} harms or is harmed by: "
            f"{', '.join([o.name for o in enemies(p)]) or 'nothing'}",
        );
        lines.append(f"good neighbours for {p.name}: {', '.join(good) or 'none known'}");
        return "\n".join(lines);
    }
    for p in plants() {
        for o in helps(p) {
            lines.append(f"{p.name} helps {o.name}");
        }
    }
    for p in plants() {
        for o in [p ->:Harms:->] {
            lines.append(f"{p.name} and {o.name} harm each other");
        }
    }
    return "\n".join(lines);
}

impl show_water(today: str) -> str {
    due = needs_water(today);
    if not due {
        return f"Nothing needs water on {today}.";
    }
    lines = [f"Needs water on {today}:"];
    for d in due {
        late = f", {d.days_late} day(s) overdue" if d.days_late > 0 else "";
        lines.append(f"  {d.bed}: {d.count} {d.plant} (last watered {d.watered}{late})");
    }
    return "\n".join(lines);
}

impl show_harvest(today: str) -> str {
    ready = ready_to_harvest(today);
    if not ready {
        return f"Nothing is ready to harvest on {today}.";
    }
    lines = [f"Ready to harvest on {today}:"];
    for r in ready {
        lines.append(
            f"  {r.bed}: {r.count} {r.plant} (planted {r.planted}, ready {r.days_over} day(s) ago)"
        );
    }
    return "\n".join(lines);
}

impl show_fits(bed_name: str) -> str {
    fit = fits(bed_name);
    lines = [f"{fit.bed} has room for {fit.room_left} more."];
    if fit.room_left < 1 {
        lines = [f"{fit.bed} is full: take something out before planting more."];
    }
    lines.append("Can go there:");
    for c in fit.good {
        why = f" (good with {', '.join(c.friends)})" if c.friends else "";
        lines.append(f"  {c.plant}{why}");
    }
    if fit.blocked {
        lines.append("Should not go there:");
        for b in fit.blocked {
            lines.append(f"  {b}");
        }
    }
    return "\n".join(lines);
}

impl show_affected(plant_name: str, bed_name: str) -> str {
    plant = find_plant(plant_name);
    links = affected(plant_name, bed_name);
    if not plantings_of(plant) {
        return f"No {plant.name} is planted, so removing it affects nothing.";
    }
    if bed_name and not [p for p in plantings_of(plant) if bed_of(p) == find_bed(bed_name)] {
        return f"No {plant.name} is planted in {find_bed(bed_name).name}, so removing it there "
            f"affects nothing.";
    }
    if not links {
        return f"Removing {plant.name} affects no other planting.";
    }
    lines = [f"Removing {plant.name} affects:"];
    for l in links {
        p = l.planting;
        lines.append(f"  {p.count} {kind_of(p).name} in {bed_of(p).name} (helped by {l.helper})");
    }
    return "\n".join(lines);
}
