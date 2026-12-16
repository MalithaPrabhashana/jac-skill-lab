impl show_beds -> str {
    return beds_text();
}

impl show_plants -> str {
    return plants_text();
}

impl show_pairs -> str {
    return pairs_text();
}

impl needs_water_today -> str {
    return water_text();
}

impl ready_today -> str {
    return harvest_text();
}

impl what_fits(bed: str) -> str {
    return fits_text(bed);
}

impl removal_affects(plant: str, bed: str) -> str {
    return affected_text(plant, bed);
}

impl new_bed(name: str, room: int) -> str {
    bed = add_bed(name, room);
    save();
    return f"Added {bed.name}, with room for {bed.room}.";
}

impl drop_bed(name: str) -> str {
    bed_name = find_bed(name).name;
    gone = remove_bed(name);
    save();
    return f"Removed {bed_name} and the {gone} plants in it.";
}

impl new_plant(name: str, water_days: int, harvest_days: int) -> str {
    kind = add_plant(name, water_days, harvest_days);
    save();
    return f"Added {kind.name}: water every {kind.water_days} days, harvest after "
        f"{kind.harvest_days} days.";
}

impl new_pair(first: str, kind: str, second: str) -> str {
    add_pair(first, kind, second);
    save();
    return f"Noted: {find_plant(first).name} {kind} {find_plant(second).name}.";
}

impl plant_in_bed(bed: str, plant: str, count: int, confirmed: bool) -> str {
    try {
        p = sow(bed, plant, count, "", confirmed);
    } except Harmful as e {
        return f"NOT PLANTED: {e}. Tell the user which plants harm each other and ask whether to "
            f"plant it anyway. Call again with confirmed=true only after they say yes.";
    }
    save();
    return f"Planted {describe(p)} in {bed_of(p).name}.";
}

impl take_out(bed: str, plant: str, count: int) -> str {
    gone = uproot(bed, plant, count);
    save();
    return f"Took {gone} {find_plant(plant).name} out of {find_bed(bed).name}.";
}

impl mark_watered(bed: str, plant: str) -> str {
    n = water_bed(bed, plant);
    save();
    return f"Watered {n} plantings in {find_bed(bed).name}.";
}

impl converse -> int {
    if not os.environ.get("OPENAI_API_KEY") and not os.environ.get("JAC_LLM_KEY") {
        print("plotkeeper: chat needs OPENAI_API_KEY set to an OpenAI API key", file=sys.stderr);
        return 1;
    }
    history: list[Message] = [];
    print(
        "Plotkeeper here. Ask about your garden, or tell me what to change. 'quit' ends the chat."
    );
    while True {
        print("you> ", end="", flush=True);
        line = sys.stdin.readline();
        if not line {
            print();
            break;
        }
        said = line.strip();
        if not said {
            continue;
        }
        if said.lower() in ["quit", "exit", "bye"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in gardener(said, today().isoformat(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif event.kind == ByEventKind.TOOL_CALL {
                    print(f"[{event.tool}]", file=sys.stderr, flush=True);
                }
            }
            print();
        } except ByError as e {
            print();
            print(f"plotkeeper: no answer: {e}", file=sys.stderr);
        }
    }
    return 0;
}
