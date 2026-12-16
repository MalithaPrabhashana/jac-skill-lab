impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl describe_planting(p: Planting) -> str {
    text = f"#{p.id} {p.count} {plant_of(p).name} in {bed_of(p).name}, planted {p.planted}";
    if p.watered {
        text += f", watered {p.watered}";
    }
    return text;
}

impl show_bed(bed: Bed) -> str {
    lines = [f"{bed.name}: {used(bed)} of {bed.room} places used"];
    for p in plantings_in(bed) {
        lines.append("  " + describe_planting(p));
    }
    return "\n".join(lines);
}

impl show_beds -> str {
    if not beds() {
        return "No beds yet.";
    }
    return "\n".join([show_bed(b) for b in beds()]);
}

impl show_plants -> str {
    lines = ["plant          water every   harvest after"];
    for p in plants() {
        lines.append(
            f"{p.name:<14} {plural(p.water_every, 'day'):<13} {plural(p.harvest_after, 'day')}"
        );
    }
    return "\n".join(lines);
}

impl show_pairs -> str {
    found = pairs();
    if not found {
        return "No pairs yet.";
    }
    return "\n".join([f"{r.a} {r.kind} {r.b}" for r in found]);
}

impl show_water(day: str) -> str {
    due = needs_water(day);
    if not due {
        return f"Nothing needs water on {day}.";
    }
    lines = [f"Needs water on {day}:"];
    for p in due {
        since = water_due(p);
        late = "" if since == day else f" (due since {since})";
        lines.append(f"  {p.count} {plant_of(p).name} in {bed_of(p).name}{late}");
    }
    return "\n".join(lines);
}

impl show_harvest(day: str) -> str {
    done = ready(day);
    lines: list[str] = [];
    if done {
        lines.append(f"Ready to harvest on {day}:");
        for p in done {
            lines.append(
                f"  {p.count} {plant_of(p).name} in {bed_of(p).name} (ready since {harvest_day(p)})"
            );
        }
    } else {
        lines.append(f"Nothing is ready to harvest on {day}.");
    }
    coming = soon(day, 7);
    if coming {
        lines.append("Ready within a week:");
        for c in coming {
            lines.append(f"  {c.count} {plant_of(c).name} in {bed_of(c).name} on {harvest_day(c)}");
        }
    }
    return "\n".join(lines);
}

impl show_fits(bed_name: str) -> str {
    bed = find_bed(bed_name);
    left = bed.room - used(bed);
    there = sorted({plant_of(p).name for p in plantings_in(bed)});
    lines = [
        f"{bed.name} has room for {plural(left, 'more plant')} (holds "
        f"{', '.join(there) or 'nothing'}).",
    ];
    if left < 1 {
        lines.append("It is full: nothing more fits until something is removed.");
    }
    for verdict in ["good", "fine", "avoid"] {
        chosen = [f for f in fits(bed.name) if f.verdict == verdict];
        if not chosen {
            continue;
        }
        title = {
            "good": "Good companions:",
            "fine": "Fine (no known effect):",
            "avoid": "Avoid:",
        }[verdict];
        lines.append(title);
        for f in chosen {
            lines.append(f"  {f.plant}" + (f" - {f.why}" if f.why else ""));
        }
    }
    return "\n".join(lines);
}

impl show_affected(plant_name: str, bed_name: str) -> str {
    starts = removal_starts(plant_name, bed_name);
    name = plant_of(starts[0]).name;
    hit = affected(plant_name, bed_name);
    where = f" from {find_bed(bed_name).name}" if bed_name.strip() else "";
    if not hit {
        return f"Removing {name}{where} affects nothing: it helps no planting in its bed.";
    }
    lines = [f"Removing {name}{where} affects {plural(len(hit), 'planting')}:"];
    for p in hit {
        lines.append(f"  {describe_planting(p)}");
    }
    return "\n".join(lines);
}
