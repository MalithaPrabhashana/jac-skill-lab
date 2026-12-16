impl key_from_env_file(path: str) -> str {
    if not os.path.exists(path) {
        return "";
    }
    with open(path) as f {
        for line in f.read().splitlines() {
            text = line.strip().removeprefix("export ").strip();
            (name, eq, value) = text.partition("=");
            if eq != "" and name.strip() == "OPENAI_API_KEY" {
                return value.strip().strip("\"'");
            }
        }
    }
    return "";
}

impl ensure_key -> bool {
    if os.environ.get("OPENAI_API_KEY", "") != "" {
        return True;
    }
    found = key_from_env_file(".env");
    if found == "" {
        return False;
    }
    os.environ["OPENAI_API_KEY"] = found;
    return True;
}

impl list_beds -> str {
    return beds_text();
}

impl list_plants -> str {
    return plants_text();
}

impl list_pairs -> str {
    return pairs_text();
}

impl list_plantings -> str {
    return plantings_text();
}

impl water_due -> str {
    return water_text(date.today());
}

impl harvest_ready -> str {
    return harvest_text(date.today());
}

impl bed_options(bed: str) -> str {
    return fits_text(bed);
}

impl removal_effects(plant: str, bed: str = "") -> str {
    return affected_text(plant, bed);
}

impl put_plants(plant: str, bed: str, count: int, confirmed: bool) -> str {
    try {
        planting = plant_in(plant, bed, count, force=confirmed);
        return f"Planted {planting_text(planting)}.";
    } except Conflict as e {
        return f"NOT PLANTED: {e}. Tell the user and ask whether to plant anyway; only if they say "
            f"yes, call put_plants again with confirmed=true.";
    }
}

impl take_plants(plant: str, bed: str, count: int = 0) -> str {
    taken = unplant(plant, bed, count);
    return f"Took {taken} {find_plant(plant).name} out of {find_bed(bed).name}.";
}

impl mark_watered(bed: str, plant: str = "") -> str {
    done = record_watering(bed, plant);
    if len(done) == 0 {
        return f"Nothing is planted in {find_bed(bed).name}, so nothing was watered.";
    }
    return "Watered: " + "; ".join([planting_text(p) for p in done]);
}

impl make_bed(name: str, room: int) -> str {
    made = add_bed(name, room);
    return f"Added {made.name}, with room for {made.room}.";
}

impl drop_bed(name: str) -> str {
    found = find_bed(name).name;
    gone = remove_bed(name);
    return f"Removed {found} and its {gone} plantings.";
}

impl teach_plant(name: str, water_every: int, harvest_after: int) -> str {
    made = add_plant(name, water_every, harvest_after);
    return f"Plotkeeper now knows {made.name}.";
}

impl teach_pair(giver: str, kind: str, taker: str) -> str {
    pair = add_pair(giver, kind, taker);
    save_garden();
    return f"Recorded: {pair.giver} {pair.kind} {pair.taker}.";
}

impl start_chat {
    if not ensure_key() {
        print(
            "plotkeeper: chat needs OPENAI_API_KEY, in the environment or in a .env file here",
            file=sys.stderr,
        );
        return;
    }
    print("Plotkeeper is listening. Ask about your garden; type 'quit' or press Ctrl-D to end.");
    history: list[Message] = [];
    forever {
        line = "";
        try {
            line = input("\nyou> ");
        } except (EOFError, KeyboardInterrupt) {
            print();
            break;
        }
        said = line.strip();
        if said == "" {
            continue;
        }
        if said.lower() in ["quit", "exit", "bye"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in converse(said, day_text(date.today()), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif event.kind == ByEventKind.TOOL_RESULT
                    and event.tool in CHANGES
                    and not event.result.startswith("NOT PLANTED")
                {
                    print(f"\n  [{event.result}]", flush=True);
                }
            }
            print();
        } except ByError as e {
            print(f"\n(no answer: {e})");
        }
    }
    print("Goodbye.");
}
