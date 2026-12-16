impl show_beds -> str {
    all_beds = beds();
    if not all_beds {
        return "No beds yet. Add one with: plotkeeper add-bed NAME ROOM";
    }
    lines: list[str] = [];
    for b in all_beds {
        lines.append(f"{b.name}: {used(b)} of {b.room} places used");
        for there in plantings_in(b) {
            lines.append("  " + describe(there));
        }
    }
    return "\n".join(lines);
}

impl show_plants -> str {
    lines = ["plant          water every  harvest after"];
    for p in sorted(plants(), key=lambda (q: Plant) -> str { q.name }) {
        lines.append(f"{p.name:<14} {p.water_every:>4} days    {p.harvest_after:>4} days");
    }
    return "\n".join(lines);
}

impl show_pairs -> str {
    good: list[str] = [];
    bad: list[str] = [];
    for p in sorted(plants(), key=lambda (q: Plant) -> str { q.name }) {
        for q in [p ->:Helps:->] {
            good.append(f"  {p.name} helps {q.name}");
        }
        for q in [p ->:Harms:->] {
            bad.append(f"  {p.name} harms {q.name}");
        }
    }
    return "\n".join(
        ["Good neighbours:"] + (good or ["  none"]) + ["Bad neighbours:"] + (bad or ["  none"])
    );
}

impl describe(there: Planting) -> str {
    p = plant_of(there);
    return f"{there.count} {p.name}, planted {there.planted}, last watered {there.watered}";
}

impl show_water -> str {
    due = needs_water();
    if not due {
        return f"Nothing needs water on {today_iso()}.";
    }
    today = date.fromisoformat(today_iso());
    lines = [f"Needs water on {today_iso()}:"];
    for there in due {
        p = plant_of(there);
        late = (today - due_on(there.watered, p.water_every)).days;
        when = "due today" if late == 0 else f"{late} day(s) overdue";
        lines.append(
            f"  {bed_of(there).name}: {there.count} {p.name} (every {p.water_every} days, last "
            f"{there.watered}, {when})",
        );
    }
    return "\n".join(lines);
}

impl show_harvest -> str {
    ready = ready_to_harvest();
    if not ready {
        return f"Nothing is ready to harvest on {today_iso()}.";
    }
    lines = [f"Ready to harvest on {today_iso()}:"];
    for there in ready {
        p = plant_of(there);
        lines.append(
            f"  {bed_of(there).name}: {there.count} {p.name} (planted {there.planted}, ready after "
            f"{p.harvest_after} days)",
        );
    }
    return "\n".join(lines);
}

impl show_fits(bed_name: str) -> str {
    advice = what_fits(bed_name);
    lines = [f"{advice.bed} has room for {advice.room_left} more."];
    if advice.room_left < 1 {
        lines.append("It is full: take something out before planting more.");
    }
    lines.append("Good neighbours for what is there:");
    lines.extend([f"  {s}" for s in advice.good] or ["  none"]);
    lines.append("Fine there:");
    lines.extend([f"  {s}" for s in advice.fine] or ["  none"]);
    lines.append("Keep out (they would harm or be harmed):");
    lines.extend([f"  {s}" for s in advice.bad] or ["  none"]);
    return "\n".join(lines);
}

impl show_affected(plant_name: str, bed_name: str) -> str {
    p = find_plant(plant_name);
    hit = removing(plant_name, bed_name);
    place = f" from {find_bed(bed_name).name}" if bed_name != "" else "";
    if not hit {
        return f"Removing {p.name}{place} affects no other planting.";
    }
    lines = [f"Removing {p.name}{place} affects:"];
    for there in hit {
        lines.append(f"  {bed_of(there).name}: {there.count} {plant_of(there).name}");
    }
    return "\n".join(lines);
}
