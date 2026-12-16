impl plural(n: int, word: str) -> str {
    if n == 1 or not word {
        return f"{n} {word}";
    }
    last = word[-1];
    if word.endswith(("s", "x", "z", "ch", "sh")) {
        return f"{n} {word}es";
    }
    if last == "y" and len(word) > 1 and word[-2] not in "aeiou" {
        return f"{n} {word[:-1]}ies";
    }
    if last == "o" and len(word) > 1 and word[-2] not in "aeiou" {
        return f"{n} {word}es";
    }
    return f"{n} {word}s";
}

impl days_text(n: int) -> str {
    if n == 0 {
        return "due today";
    }
    if n > 0 {
        return f"{plural(n, 'day')} overdue";
    }
    return f"in {plural(-n, 'day')}";
}

impl planting_line(p: Planting) -> str {
    return f"{plural(p.count, plant_of(p).name)}, planted {p.planted.isoformat()}, last watered "
        f"{p.watered.isoformat()}";
}

impl show_beds -> str {
    beds = all_beds();
    if not beds {
        return "No beds yet. Add one with: plotkeeper add-bed NAME SIZE";
    }
    lines: list[str] = [];
    for b in beds {
        lines.append(f"{b.name}: {used(b)} of {b.size} planted, room for {room_left(b)} more");
        held = plantings_in(b);
        if not held {
            lines.append("  (empty)");
        }
        for p in held {
            lines.append("  " + planting_line(p));
        }
    }
    return "\n".join(lines);
}

impl show_bed(name: str) -> str {
    b = find_bed(name);
    lines = [f"{b.name}: {used(b)} of {b.size} planted, room for {room_left(b)} more"];
    for p in plantings_in(b) {
        lines.append("  " + planting_line(p));
    }
    return "\n".join(lines);
}

impl show_plants -> str {
    lines: list[str] = [];
    for p in all_plants() {
        lines.append(
            f"{p.name}: water every {plural(p.water_every, 'day')}, ready "
            f"{plural(p.harvest_after, 'day')} after planting",
        );
    }
    return "\n".join(lines);
}

impl show_pairs(about: str = "") -> str {
    pairs = all_pairs(about);
    if not pairs {
        return "No pairs" + (f" for {find_plant(about).name}." if about.strip() else ".");
    }
    helping = [f"  {p.helper} helps {p.other}" for p in pairs if p.relation == "helps"];
    harming = [f"  {p.helper} harms {p.other}" for p in pairs if p.relation == "harms"];
    lines: list[str] = [];
    if helping {
        lines.append("Good neighbours:");
        lines.extend(helping);
    }
    if harming {
        lines.append("Bad neighbours:");
        lines.extend(harming);
    }
    return "\n".join(lines);
}

impl show_water(today: date) -> str {
    due = needs_water(today);
    if not due {
        return f"Nothing needs water today ({today.isoformat()}).";
    }
    lines = [f"Needs water today ({today.isoformat()}):"];
    for p in due {
        late = (today - water_due(p)).days;
        lines.append(
            f"  {bed_of(p).name}: {plural(p.count, plant_of(p).name)}, {days_text(late)} (last "
            f"watered {p.watered.isoformat()})",
        );
    }
    return "\n".join(lines);
}

impl show_harvest(today: date) -> str {
    ripe = ready_to_harvest(today);
    if not ripe {
        return f"Nothing is ready to harvest yet ({today.isoformat()}).";
    }
    lines = [f"Ready to harvest ({today.isoformat()}):"];
    for p in ripe {
        since = (today - harvest_due(p)).days;
        when = "since today" if since == 0 else f"for {plural(since, 'day')}";
        lines.append(
            f"  {bed_of(p).name}: {plural(p.count, plant_of(p).name)}, planted "
            f"{p.planted.isoformat()}, ready {when}",
        );
    }
    return "\n".join(lines);
}

impl show_fit(bed_name: str) -> str {
    fit = what_fits(bed_name);
    lines = [f"{fit.bed} has room for {plural(fit.room, 'more plant')}."];
    if fit.room == 0 {
        lines.append("It is full: take something out before planting more.");
    }
    if fit.good {
        lines.append("Can go in:");
        for c in fit.good {
            notes: list[str] = [];
            if c.helps {
                notes.append("helps " + ", ".join(c.helps));
            }
            if c.helped_by {
                notes.append("helped by " + ", ".join(c.helped_by));
            }
            if c.already {
                notes.append(f"{c.already} already there");
            }
            lines.append(f"  {c.plant}" + (f" ({'; '.join(notes)})" if notes else ""));
        }
    }
    if fit.bad {
        lines.append("Keep out:");
        for x in fit.bad {
            lines.append(f"  {x.plant} ({'; '.join(x.reasons)})");
        }
    }
    return "\n".join(lines);
}

impl show_affected(plant_name: str, bed_name: str = "") -> str {
    gone = find_plant(plant_name).name;
    where = f" from {find_bed(bed_name).name}" if bed_name.strip() else "";
    effects = affected_by_removal(plant_name, bed_name);
    if not effects {
        return f"Removing {gone}{where} affects no other planting: it helps nothing planted beside "
            f"it.";
    }
    lines = [f"Removing {gone}{where} affects {plural(len(effects), 'planting')}:"];
    for e in effects {
        lines.append(
            f"  {e.bed}: {plural(e.count, e.plant)} (planted {e.planted.isoformat()}), helped by "
            f"{e.helped_by}",
        );
    }
    return "\n".join(lines);
}
