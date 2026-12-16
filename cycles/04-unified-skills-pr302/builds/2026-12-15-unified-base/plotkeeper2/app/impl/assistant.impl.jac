impl on_day(day: str) -> date {
    if day.strip() == "" or day.strip().lower() == "today" {
        return date.today();
    }
    try {
        return date.fromisoformat(day.strip());
    } except ValueError {
        raise GardenError(f"'{day}' is not a date like 2026-12-15");
    }
}

impl list_beds -> str {
    return describe_beds();
}

impl list_plants -> str {
    return describe_plants();
}

impl list_pairs(plant: str) -> str {
    return describe_pairs(plant);
}

impl water_due(day: str) -> str {
    return describe_water(on_day(day));
}

impl harvest_ready(day: str) -> str {
    return describe_harvest(on_day(day));
}

impl bed_options(bed: str) -> str {
    return describe_fits(bed);
}

impl removal_effects(plant: str, bed: str) -> str {
    return describe_affected(plant, bed);
}

impl create_bed(name: str, room: int) -> str {
    made = add_bed(name, room);
    save_garden();
    return f"Added {made.name}, with room for {made.room}.";
}

impl delete_bed(name: str) -> str {
    named = find_bed(name).name;
    gone = remove_bed(name);
    save_garden();
    return f"Removed {named} and its {gone} planting(s).";
}

impl change_bed_room(name: str, room: int) -> str {
    changed = resize_bed(name, room);
    save_garden();
    return f"{changed.name} now has room for {changed.room}.";
}

impl learn_plant(name: str, water_every: int, harvest_after: int) -> str {
    made = add_plant(name, water_every, harvest_after);
    save_garden();
    return f"Added {made.name}: water every {made.water_every} days, harvest after "
        f"{made.harvest_after}.";
}

impl record_pair(plant: str, helps_it: bool, other: str, both_ways: bool) -> str {
    said = add_pair(plant, other, helps_it);
    if both_ways {
        said += "; " + add_pair(other, plant, helps_it);
    }
    save_garden();
    return said + ".";
}

impl plant_in_bed(plant_name: str, bed: str, count: int, day: str, confirmed: bool) -> str {
    try {
        put = plant(plant_name, bed, count, on_day(day), confirmed);
    } except HarmWarning as w {
        return f"NOT PLANTED: {w}. Tell the user this and ask whether to plant it anyway. Call "
            f"again with confirmed=true only after they say yes.";
    }
    save_garden();
    into = bed_of(put);
    return f"Planted {count} x {plant_of(put).name} in {into.name} ({room_left(into)} places left).";
}

impl take_out(plant_name: str, bed: str, count: int) -> str {
    taken = unplant(plant_name, bed, count);
    save_garden();
    return f"Took {taken} x {find_plant(plant_name).name} out of {find_bed(bed).name}.";
}

impl mark_watered(bed: str, plant_name: str, day: str) -> str {
    n = water(bed, plant_name, on_day(day));
    save_garden();
    return f"Recorded watering of {n} planting(s) in {find_bed(bed).name}.";
}

impl show_event(event: ByEvent) {
    if event.kind == ByEventKind.TEXT {
        print(event.text, end="", flush=True);
    } elif event.kind == ByEventKind.TOOL_CALL {
        print(f"  [{event.tool}]", flush=True);
    }
}

impl chat_loop -> int {
    if os.environ.get("OPENAI_API_KEY", "") == "" {
        print("plotkeeper: chat needs OPENAI_API_KEY in the environment", file=sys.stderr);
        return 1;
    }
    load_garden();
    print("Plotkeeper: ask about your garden. Type 'quit' or press Ctrl-D to end.");
    history: list[Message] = [];
    while True {
        try {
            line = input("\nyou> ");
        } except EOFError {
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
            for event in gardener(said, date.today().isoformat(), history) {
                show_event(event);
            }
            print();
        } except ByError as e {
            print(f"\nplotkeeper: the assistant could not answer: {e}", file=sys.stderr);
        }
    }
    return 0;
}
