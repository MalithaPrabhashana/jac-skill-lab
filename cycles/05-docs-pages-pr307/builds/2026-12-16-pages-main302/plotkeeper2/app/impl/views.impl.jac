impl describe_beds -> str {
    beds = all_beds();
    if not beds {
        return "No beds yet.";
    }
    lines: list[str] = [];
    for b in beds {
        lines.append(f"{b.name}: room for {b.room}, {room_left(b)} free");
        for p in plantings_in(b) {
            lines.append(
                f"  {p.count} {plant_of(p).name}, planted {p.planted}, watered {p.watered}"
            );
        }
    }
    return "\n".join(lines);
}

impl describe_plants -> str {
    return "\n".join([
        f"{p.name}: water every {p.water_every} days, harvest after {p.harvest_after} days"
        for p in all_plants()
    ]);
}

impl describe_pairs(plant_name: str) -> str {
    only = "";
    if plant_name.strip() != "" {
        only = find_plant(plant_name).name;
    }
    lines = [
        f"{pr.first} {pr.kind} {pr.second}"
        for pr in all_pairs()
        if only == "" or pr.first == only or pr.second == only
    ];
    if not lines {
        return f"{only} neither helps nor harms any plant, nor is helped or harmed by one.";
    }
    return "\n".join(lines);
}

impl describe_water(today: date) -> str {
    due = needs_water(today);
    if not due {
        return "Nothing needs water today.";
    }
    lines: list[str] = [];
    for d in due {
        late = "" if d.days_late == 0 else f", {days(d.days_late)} late";
        lines.append(f"{d.bed}: {d.count} {d.plant} (last watered {d.watered}{late})");
    }
    return "\n".join(lines);
}

impl describe_harvest(today: date) -> str {
    ready = ready_to_harvest(today);
    if not ready {
        return "Nothing is ready to harvest.";
    }
    lines: list[str] = [];
    for r in ready {
        since = "ready today" if r.days_ready == 0 else f"ready for {days(r.days_ready)}";
        lines.append(f"{r.bed}: {r.count} {r.plant} (planted {r.planted}, {since})");
    }
    return "\n".join(lines);
}

impl describe_fits(bed_name: str) -> str {
    a = what_fits(bed_name);
    lines: list[str] = [
        f"{a.bed} has room for {a.room_left} more."
            if a.room_left > 0
            else f"{a.bed} is full: nothing more fits until something comes out.",
    ];
    if a.good {
        lines.append("Good there:");
        for c in a.good {
            lines.append(f"  {c.plant}: {c.why}");
        }
    }
    if a.fine {
        lines.append("Fine there: " + ", ".join(a.fine));
    }
    if a.avoid {
        lines.append("Avoid:");
        for c in a.avoid {
            lines.append(f"  {c.plant}: {c.why}");
        }
    }
    return "\n".join(lines);
}

impl describe_affected(plant_name: str, bed_name: str) -> str {
    found = removal_affects(plant_name, bed_name);
    name = find_plant(plant_name).name;
    if not found {
        return f"Removing {name} affects no other planting.";
    }
    lines: list[str] = [f"Removing {name} affects:"];
    for f in found {
        lines.append(
            f"  {f.count} {f.plant} in {f.bed}, planted {f.planted} (helped by {f.helped_by})"
        );
    }
    return "\n".join(lines);
}

impl days(n: int) -> str {
    return "1 day" if n == 1 else f"{n} days";
}
