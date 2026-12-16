impl show_beds -> str {
    return beds_text();
}

impl show_plants -> str {
    return plants_text();
}

impl show_pairs -> str {
    return pairs_text();
}

impl needs_water_on(day: str) -> str {
    return water_text(day);
}

impl ready_to_harvest_on(day: str) -> str {
    return harvest_text(day);
}

impl what_can_go_in(bed: str) -> str {
    return fits_text(bed);
}

impl affected_if_removed(plant: str, bed: str) -> str {
    return affected_text(plant, bed);
}

impl add_bed_to_garden(name: str, room: int) -> str {
    made = add_bed(name, room);
    save(garden_path);
    return f"added bed {made.name} with room for {made.room}";
}

impl remove_bed_from_garden(name: str) -> str {
    called = find_bed(name).name;
    gone = remove_bed(name);
    save(garden_path);
    return f"removed bed {called} and the {gone} plants in it";
}

impl add_plant_kind(name: str, water_days: int, harvest_days: int) -> str {
    made = add_plant(name, water_days, harvest_days);
    save(garden_path);
    return f"added {made.name}: water every {made.water_days} days, ready after "
        f"{made.harvest_days} days";
}

impl add_pair(first: str, how: str, second: str) -> str {
    said = relate(first, how, second);
    save(garden_path);
    return said;
}

impl plant_in_bed(plant: str, bed: str, count: int, planted_on: str, go_ahead: bool) -> str {
    try {
        made = put(plant, bed, count, planted_on, go_ahead);
    } except Harmful as e {
        return f"NOT PLANTED: {e}. Ask the user whether to plant it anyway.";
    }
    save(garden_path);
    where = bed_of(made);
    return f"planted {count} {plant_of(made).name} in bed {where.name} on {made.planted}; "
        f"{free(where)} places left";
}

impl take_out_of_bed(plant: str, bed: str, count: int) -> str {
    gone = take_out(plant, bed, count);
    save(garden_path);
    return f"took {gone} {find_plant(plant).name} out of bed {find_bed(bed).name}";
}

impl record_watering(bed: str, plant: str, day: str) -> str {
    done = water(bed, plant, day);
    save(garden_path);
    return f"recorded watering of {done} planting(s) in bed {find_bed(bed).name}";
}

impl answer(text: str, history: list[Message]) {
    print("plotkeeper> ", end="", flush=True);
    try {
        for event in assistant(text, today_iso(), history) {
            if event.kind == ByEventKind.TEXT {
                print(event.text, end="", flush=True);
            } elif event.kind == ByEventKind.TOOL_RESULT
                and event.tool in CHANGES
                and not event.result.startswith("NOT ")
            {
                print(f"[{event.result}]", flush=True);
                print("plotkeeper> ", end="", flush=True);
            }
        }
        print();
    } except ByError as e {
        print();
        print(f"(the assistant could not answer: {e})", file=sys.stderr);
    }
}

impl chat(path: str) -> int {
    if not os.environ.get("OPENAI_API_KEY", "") {
        print("plotkeeper: the assistant needs OPENAI_API_KEY in the environment", file=sys.stderr);
        return 3;
    }
    garden_path = path;
    print("Plotkeeper: ask about your garden, or tell me what to change. Type quit to end.");
    history: list[Message] = [];
    while True {
        try {
            line = input("you> ");
        } except EOFError {
            print();
            break;
        } except KeyboardInterrupt {
            print();
            break;
        }
        text = line.strip();
        if not text {
            continue;
        }
        if text.lower() in {"quit", "exit", "bye"} {
            break;
        }
        answer(text, history);
    }
    return 0;
}
