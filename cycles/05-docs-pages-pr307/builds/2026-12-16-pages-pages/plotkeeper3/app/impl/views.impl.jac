impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl planting_text(p: Planting) -> str {
    return f"{p.count} {plant_of(p).name} in bed {bed_of(p).name}, planted {p.planted}, last "
        f"watered {p.watered}";
}

impl bed_text(bed: Bed) -> str {
    lines = [f"bed {bed.name}: {used(bed)} of {bed.room} places used, {free(bed)} free"];
    for p in plantings_in(bed) {
        lines.append(
            f"  {p.count} {plant_of(p).name}, planted {p.planted}, last watered {p.watered}"
        );
    }
    return "\n".join(lines);
}

impl beds_text -> str {
    shown = [bed_text(b) for b in beds()];
    return "\n".join(shown)
        if shown
        else "There are no beds yet. Add one with `plotkeeper add-bed NAME --room N`.";
}

impl plants_text -> str {
    lines = ["plant          water every   ready after"];
    for p in plants() {
        lines.append(
            f"{p.name:<14} {plural(p.water_days, 'day'):<13} {plural(p.harvest_days, 'day')}"
        );
    }
    return "\n".join(lines);
}

impl pairs_text -> str {
    lines = ["helps:"];
    for (a, b) in pairs("helps") {
        lines.append(f"  {a} helps {b}");
    }
    lines.append("harms:");
    for (a, b) in pairs("harms") {
        lines.append(f"  {a} harms {b}");
    }
    return "\n".join(lines);
}

impl water_text(day: str) -> str {
    due = needs_water(day);
    if not due {
        return "Nothing needs water today.";
    }
    lines = ["Needs water:"];
    for d in due {
        lines.append(
            f"  bed {d.bed}: {d.count} {d.plant} (last watered {plural(d.days, 'day')} ago)"
        );
    }
    return "\n".join(lines);
}

impl harvest_text(day: str) -> str {
    due = ready_to_harvest(day);
    if not due {
        return "Nothing is ready to harvest yet.";
    }
    lines = ["Ready to harvest:"];
    for d in due {
        late = f" ({plural(d.days, 'day')} past ready)" if d.days > 0 else "";
        lines.append(f"  bed {d.bed}: {d.count} {d.plant}{late}");
    }
    return "\n".join(lines);
}

impl fits_text(bed_name: str) -> str {
    bed = find_bed(bed_name);
    there = sorted({plant_of(p).name for p in plantings_in(bed)});
    lines = [
        f"bed {bed.name} holds "
            + (", ".join(there) if there else "nothing yet")
            + f"; {plural(free(bed), 'place')} free.",
    ];
    if free(bed) == 0 {
        lines.append("It is full: nothing more can go in until something comes out.");
        return "\n".join(lines);
    }
    fits = what_fits(bed_name);
    good = [f for f in fits if f.verdict == "good"];
    fine = [f.plant for f in fits if f.verdict == "fine"];
    bad = [f for f in fits if f.verdict == "bad"];
    if good {
        lines.append("Good there:");
        for f in good {
            lines.append(f"  {f.plant} ({'; '.join(f.reasons)})");
        }
    }
    if fine {
        lines.append("Fine there: " + ", ".join(fine));
    }
    if bad {
        lines.append("Keep out:");
        for f in bad {
            lines.append(f"  {f.plant} ({'; '.join(f.reasons)})");
        }
    }
    return "\n".join(lines);
}

impl affected_text(plant_name: str, bed_name: str) -> str {
    plant = find_plant(plant_name);
    hit = affected_by_removal(plant_name, bed_name);
    place = f" from bed {find_bed(bed_name).name}" if bed_name else "";
    if not hit {
        return f"Removing {plant.name}{place} affects nothing: no planting relies on it.";
    }
    lines = [f"Removing {plant.name}{place} affects:"];
    for p in hit {
        lines.append(f"  {p.count} {plant_of(p).name} in bed {bed_of(p).name}");
    }
    return "\n".join(lines);
}
