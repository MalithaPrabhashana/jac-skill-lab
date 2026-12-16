impl today_is -> str {
    return parse_day(chat_day).isoformat();
}

impl list_beds -> str {
    beds = all_beds();
    if len(beds) == 0 {
        return "There are no beds yet.";
    }
    return "\n".join([describe_bed(b) for b in beds]);
}

impl show_bed(bed: str) -> str {
    return describe_bed(find_bed(bed));
}

impl list_plants -> str {
    return "\n".join([
        f"{p.name}: water every {p.water_every} day(s), ready {p.harvest_after} days after planting"
        for p in all_plants()
    ]);
}

impl list_pairs(plant: str = "") -> str {
    lines = all_pairs() if plant.strip() == "" else pairs_of(find_plant(plant));
    if len(lines) == 0 {
        return "No pairs known.";
    }
    return "\n".join(lines);
}

impl create_bed(name: str, size: int) -> str {
    b = add_bed(name, size);
    save_garden();
    return f"Added {b.name}, with room for {b.size}.";
}

impl delete_bed(bed: str, with_plantings: bool = False) -> str {
    name = find_bed(bed).name;
    gone = remove_bed(bed, with_plantings);
    save_garden();
    return f"Removed {name} and {gone} planting(s).";
}

impl create_plant(name: str, water_every_days: int, harvest_after_days: int) -> str {
    p = add_plant(name, water_every_days, harvest_after_days);
    save_garden();
    return f"Added {p.name}: water every {p.water_every} day(s), ready {p.harvest_after} days "
        f"after planting.";
}

impl record_pair(first: str, kind: str, second: str) -> str {
    line = add_pair(first, kind.strip().lower(), second);
    save_garden();
    return f"Recorded: {line}.";
}

impl plant_bed(bed: str, plant: str, count: int, confirmed: bool = False) -> str {
    b = find_bed(bed);
    p = find_plant(plant);
    bad = conflicts(b, p);
    if len(bad) > 0 and not confirmed {
        return f"NOT PLANTED: in {b.name}, "
            + "; ".join(bad)
            + ". Tell the user and ask whether to plant anyway.";
    }
    spot = plant_in(bed, plant, count, parse_day(chat_day), confirmed);
    save_garden();
    return f"Planted {count} {p.name} in {b.name} on {spot.planted} ({used(b)} of {b.size} places "
        f"used).";
}

impl remove_plants(bed: str, plant: str, count: int = 0) -> str {
    b = find_bed(bed);
    p = find_plant(plant);
    gone = unplant(bed, plant, count);
    save_garden();
    return f"Took {gone} {p.name} out of {b.name}.";
}

impl mark_watered(bed: str, plant: str = "") -> str {
    b = find_bed(bed);
    day = parse_day(chat_day);
    n = record_watering(bed, plant, day);
    save_garden();
    return f"Recorded watering of {n} planting(s) in {b.name} on {day.isoformat()}.";
}

impl water_today -> str {
    day = parse_day(chat_day);
    due = needs_water(day);
    if len(due) == 0 {
        return f"Nothing needs water on {day.isoformat()}.";
    }
    return "\n".join([
        f"{w.bed}: {w.count} {w.plant}, last watered {w.last}, {w.late} day(s) late"
        for w in due
    ]);
}

impl harvest_today -> str {
    day = parse_day(chat_day);
    ripe = ready_to_harvest(day);
    if len(ripe) == 0 {
        return f"Nothing is ready to harvest on {day.isoformat()}.";
    }
    return "\n".join([
        f"{r.bed}: {r.count} {r.plant}, planted {r.planted}, ready since {r.ready}"
        for r in ripe
    ]);
}

impl fits_bed(bed: str) -> str {
    room = room_in(bed);
    name = find_bed(bed).name;
    if room <= 0 {
        return f"{name} is full.";
    }
    rows: list[str] = [];
    for f in fits(bed) {
        rows.append(
            f.plant + (f" (good with {', '.join(f.friends)})" if len(f.friends) > 0 else "")
        );
    }
    return f"{name} has room for {room} more. Plants that can go there: " + "; ".join(rows);
}

impl affected_by_removing(plant: str, bed: str = "") -> str {
    p = find_plant(plant);
    hit = affected(plant, bed);
    if len(hit) == 0 {
        return f"Removing {p.name} affects nothing.";
    }
    return f"Removing {p.name} affects:\n"
        + "\n".join([f"{a.bed}: {a.count} {a.plant} (helped by {a.via})" for a in hit]);
}

impl show_events(events: Iterator[ByEvent]) -> str {
    said = "";
    writing = False;
    for event in events {
        if event.kind == ByEventKind.TEXT {
            if not writing {
                print("plotkeeper> ", end="");
                writing = True;
            }
            print(event.text, end="", flush=True);
            said += event.text;
        } elif event.kind == ByEventKind.TOOL_CALL {
            if writing {
                print();
                writing = False;
            }
            print(f"  ({event.tool})", flush=True);
        }
    }
    print();
    return said;
}

impl has_key -> bool {
    return os.environ.get("OPENAI_API_KEY", "").strip() != ""
        or os.environ.get("JAC_LLM_KEY", "").strip() != "";
}

impl chat(day_text: str) -> int {
    chat_day = day_text;
    parse_day(chat_day);
    history: list[Message] = [];
    print(
        "Plotkeeper here. Ask about your garden, or tell me what to change. Type 'exit' to leave."
    );
    forever {
        line = "";
        try {
            line = input("\nyou> ");
        } except EOFError {
            print();
            break;
        } except KeyboardInterrupt {
            print();
            break;
        }
        text = line.strip();
        if text == "" {
            continue;
        }
        if text.lower() in ["exit", "quit", "bye"] {
            break;
        }
        try {
            show_events(assistant(text, parse_day(chat_day).isoformat(), history));
        } except ByError as e {
            print(f"\n(no answer: {e})");
        } except KeyboardInterrupt {
            print("\n(stopped)");
        }
    }
    return 0;
}
