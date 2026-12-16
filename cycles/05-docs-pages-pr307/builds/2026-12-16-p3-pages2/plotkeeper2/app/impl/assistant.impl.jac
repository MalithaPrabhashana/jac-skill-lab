impl done(text: str) -> str {
    save(GARDEN_FILE);
    return "Done: " + text;
}

impl look_at_beds -> str {
    return show_beds();
}

impl look_at_plants -> str {
    return show_plants();
}

impl look_at_pairs -> str {
    return show_pairs();
}

impl water_due -> str {
    return show_water();
}

impl harvest_due -> str {
    return show_harvest();
}

impl what_can_go_in(bed: str) -> str {
    return show_fits(bed);
}

impl affected_by_removing(plant: str, bed: str) -> str {
    return show_affected(plant, bed);
}

impl add_new_bed(name: str, room: int) -> str {
    b = add_bed(name, room);
    return done(f"Added {b.name}, with room for {b.room}.");
}

impl remove_whole_bed(name: str) -> str {
    gone = remove_bed(name);
    return done(f"Removed the bed and the {gone} plants in it.");
}

impl add_new_plant(name: str, water_every: int, harvest_after: int) -> str {
    p = add_plant(name, water_every, harvest_after);
    return done(
        f"Added {p.name}: water every {p.water_every} days, ready after {p.harvest_after} days."
    );
}

impl add_neighbour_pair(first: str, relation: str, second: str) -> str {
    return done("Recorded: " + add_pair(first, relation, second) + ".");
}

impl plant_in_bed(
    plant: str, bed: str, count: int, planted_on: str, user_agreed_despite_harm: bool
) -> str {
    try {
        there = plant_in(plant, bed, count, planted_on, user_agreed_despite_harm);
    } except Harmful as e {
        return f"NOT PLANTED, nothing changed: {e}. Tell the user and ask whether to plant anyway.";
    }
    return done(f"Planted {there.count} {plant_of(there).name} in {bed_of(there).name}.");
}

impl take_out(plant: str, bed: str, count: int) -> str {
    gone = unplant(plant, bed, count);
    return done(f"Took out {gone}.");
}

impl record_watering(bed: str, plant: str, watered_on: str) -> str {
    n = water(bed, plant, watered_on);
    return done(f"Recorded watering of {n} planting(s).");
}

impl has_key -> bool {
    return os.environ.get("OPENAI_API_KEY", "") != "" or os.environ.get("JAC_LLM_KEY", "") != "";
}

impl chat -> int {
    if not has_key() {
        print(
            "plotkeeper: chat needs an OpenAI API key in OPENAI_API_KEY; the plain commands work "
            "without it",
            file=sys.stderr,
        );
        return 3;
    }
    print("Plotkeeper here. Ask about your garden, or tell me what to change. Type 'quit' to end.");
    history: list[Message] = [];
    while True {
        line = "";
        try {
            line = input("\nyou> ").strip();
        } except (EOFError, KeyboardInterrupt) {
            print();
            break;
        }
        if line == "" {
            continue;
        }
        if line.lower() in ["quit", "exit", "bye", "q"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in assistant(line, today_iso(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif event.kind == ByEventKind.TOOL_RESULT
                    and event.tool in CHANGES
                    and event.result.startswith("Done: ")
                {
                    print(f"[{event.result[6:]}]\nplotkeeper> ", end="", flush=True);
                }
            }
            print();
        } except ByError as e {
            print(f"(no answer: {e})");
        }
    }
    return 0;
}
