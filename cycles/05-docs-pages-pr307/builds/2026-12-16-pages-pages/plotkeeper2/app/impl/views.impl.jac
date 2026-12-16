impl plural(n: int, word: str) -> str {
    if n == 1 {
        return f"1 {word}";
    }
    if word.endswith("o") or word.endswith("sh") or word.endswith("s") {
        return f"{n} {word}es";
    }
    return f"{n} {word}s";
}

impl planting_line(p: Planting) -> str {
    return f"{plural(p.count, plant_of(p).name)}, planted {p.planted}, last watered {p.watered}";
}

impl show_beds -> str {
    all_beds = beds();
    if not all_beds {
        return "No beds yet. Add one with `plotkeeper add-bed NAME CAPACITY`.";
    }
    lines: list[str] = [];
    for b in sorted(all_beds, key=lambda (b: Bed) -> str { b.name }) {
        held = plantings_in(b);
        what = ", ".join([plural(p.count, plant_of(p).name) for p in held]) or "empty";
        lines.append(f"{b.name}: {used(b)} of {b.capacity} places used ({what})");
    }
    return "\n".join(lines);
}

impl show_bed(name: str) -> str {
    b = find_bed(name);
    lines = [f"{b.name}: {used(b)} of {b.capacity} places used"];
    for p in plantings_in(b) {
        lines.append("  " + planting_line(p));
    }
    if len(lines) == 1 {
        lines.append("  nothing planted");
    }
    return "\n".join(lines);
}

impl show_plants -> str {
    lines: list[str] = [];
    for k in plants() {
        lines.append(
            f"{k.name}: water every {plural(k.water_every, 'day')}, ready {k.days_to_harvest} days "
            f"after planting",
        );
    }
    return "\n".join(lines);
}

impl show_companions(plant_name: str) -> str {
    k = find_plant(plant_name);
    helps_it = [o.name for o in [k <-:Helps:<-]];
    it_helps = [o.name for o in [k ->:Helps:->]];
    bad = sorted(set([o.name for o in [k ->:Harms:->]] + [o.name for o in [k <-:Harms:<-]]));
    lines = [k.name + ":"];
    lines.append("  helps: " + (", ".join(sorted(it_helps)) or "nothing known"));
    lines.append("  helped by: " + (", ".join(sorted(helps_it)) or "nothing known"));
    lines.append("  keep apart from: " + (", ".join(bad) or "nothing known"));
    return "\n".join(lines);
}
