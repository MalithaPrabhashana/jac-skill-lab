impl show_beds -> str {
    return beds_text();
}

impl show_plants -> str {
    return plants_text();
}

impl show_pairs(plant: str) -> str {
    return pairs_text(plant);
}

impl needs_water(day: str) -> str {
    return water_text(day or today().isoformat());
}

impl ready_to_harvest(day: str) -> str {
    return harvest_text(day or today().isoformat());
}

impl what_fits_in(bed: str) -> str {
    return fits_text(bed);
}

impl removal_impact(plant: str, bed: str) -> str {
    return impact_text(plant, bed);
}

impl saved(said: str) -> str {
    save_garden(garden_path);
    return said;
}

impl plant_in_bed(bed: str, plant: str, count: int, confirmed: bool) -> str {
    key = tidy(bed) + "|" + tidy(plant);
    allowed = confirmed and key in warned and warned[key] < turn;
    try {
        return saved(plant_in(bed, plant, count, today().isoformat(), allowed));
    } except Harmful as e {
        warned[key] = turn;
        return f"NOT PLANTED. {e}. Tell the user which plants would harm each other and ask "
            f"whether to plant anyway. Only after they say yes, call plant_in_bed again with "
            f"confirmed=true.";
    }
}

impl remove_from_bed(bed: str, plant: str, count: int) -> str {
    return saved(unplant(bed, plant, count));
}

impl record_watering(bed: str, plant: str) -> str {
    return saved(mark_watered(bed, plant, today().isoformat()));
}

impl make_bed(name: str, room: int) -> str {
    return saved(add_bed(name, room));
}

impl drop_bed(name: str) -> str {
    return saved(remove_bed(name));
}

impl make_plant(name: str, water_every: int, harvest_after: int) -> str {
    return saved(add_plant(name, water_every, harvest_after));
}

impl make_pair(plant: str, kind: str, other: str, both_ways: bool) -> str {
    return saved(add_pair(plant, kind, other, both_ways));
}

impl is_change(tool: str) -> bool {
    return tool in [
        "plant_in_bed",
        "remove_from_bed",
        "record_watering",
        "make_bed",
        "drop_bed",
        "make_plant",
        "make_pair",
    ];
}

impl say(message: str, history: list[Message]) {
    turn += 1;
    print("plotkeeper> ", end="", flush=True);
    try {
        for event in reply(message, today().isoformat(), history) {
            if event.kind == ByEventKind.TEXT {
                print(event.text, end="", flush=True);
            } elif event.kind == ByEventKind.TOOL_RESULT
                and is_change(event.tool)
                and not event.result.startswith("NOT PLANTED")
            {
                print(f"\n  [{event.result}]", flush=True);
            }
        }
    } except ByError as e {
        print(f"\n(no answer: {e})", end="");
    }
    print("\n", flush=True);
}

impl chat(path: str) -> int {
    if not os.environ.get("OPENAI_API_KEY", "") {
        print("plotkeeper: chat needs OPENAI_API_KEY set to an OpenAI API key", file=sys.stderr);
        return 2;
    }
    garden_path = path;
    history: list[Message] = [];
    print(
        "Plotkeeper: ask about your garden, or tell me what to change. 'quit' or Ctrl-D ends the "
        "chat.\n",
    );
    forever {
        line = "";
        try {
            line = input("you> ").strip();
        } except (EOFError, KeyboardInterrupt) {
            print();
            break;
        }
        if not line {
            continue;
        }
        if line.lower() in ["quit", "exit", "bye", "q"] {
            break;
        }
        say(line, history);
    }
    print("Goodbye, and happy gardening.");
    return 0;
}
