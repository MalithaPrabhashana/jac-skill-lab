impl kept(did: str) -> str {
    save(garden_path);
    return did;
}

impl refused(e: GardenError) -> str {
    return f"Not done: {e}";
}

impl list_beds -> str {
    return show_beds();
}

impl list_plants -> str {
    return show_plants();
}

impl list_pairs -> str {
    return show_pairs();
}

impl list_plantings -> str {
    return show_plantings();
}

impl what_needs_water -> str {
    return show_water(today_text);
}

impl what_to_harvest -> str {
    return show_harvest(today_text);
}

impl what_fits(bed: str) -> str {
    try {
        return show_fits(bed);
    } except GardenError as e {
        return refused(e);
    }
}

impl plant_companions(plant: str) -> str {
    try {
        return show_companions(plant);
    } except GardenError as e {
        return refused(e);
    }
}

impl affected_by_removing(plant: str) -> str {
    try {
        return show_affected(plant);
    } except GardenError as e {
        return refused(e);
    }
}

impl plant_in_bed(plant: str, bed: str, count: int, confirmed: bool) -> str {
    try {
        key = find_plant(plant).name + "|" + find_bed(bed).name;
    } except GardenError as e {
        return refused(e);
    }
    allowed = confirmed and warned.get(key, turn) < turn;
    try {
        made = sow(plant, bed, count, today_text, allowed);
    } except Clash as e {
        warned[key] = turn;
        if confirmed {
            return f"NOT PLANTED. {e}. The user has not been warned of this in an earlier message: "
                f"warn them and ask whether to plant anyway.";
        }
        return f"NOT PLANTED. {e}. Tell the user this and ask whether to plant anyway; only after "
            f"they say yes, call again with confirmed=true.";
    } except GardenError as e {
        return refused(e);
    }
    place = bed_of(made);
    return kept(
        f"Planted {count} {plant_of(made).name} in {place.name} on {made.planted} "
            + f"({used(place)}/{place.capacity} used).",
    );
}

impl remove_planting(plant: str, bed: str, count: int) -> str {
    try {
        n = unplant(plant, bed, count);
        return kept(f"Took out {n} {find_plant(plant).name} from {find_bed(bed).name}.");
    } except GardenError as e {
        return refused(e);
    }
}

impl record_watering(bed: str, plant: str) -> str {
    try {
        n = water(bed, plant, today_text);
        return kept(f"Recorded watering of {plural(n, 'planting')} in {find_bed(bed).name} today.");
    } except GardenError as e {
        return refused(e);
    }
}

impl new_bed(name: str, capacity: int) -> str {
    try {
        b = add_bed(name, capacity);
        return kept(f"Added {b.name}, with room for {plural(b.capacity, 'plant')}.");
    } except GardenError as e {
        return refused(e);
    }
}

impl drop_bed(name: str) -> str {
    try {
        return kept(f"Removed {remove_bed(name)}.");
    } except GardenError as e {
        return refused(e);
    }
}

impl new_plant(name: str, water_every: int, harvest_days: int) -> str {
    try {
        p = add_plant(name, water_every, harvest_days);
        return kept(f"Added {p.name}.");
    } except GardenError as e {
        return refused(e);
    }
}

impl new_pair(kind: str, plant: str, other: str) -> str {
    try {
        return kept(f"Recorded: {add_pair(kind, plant, other)}.");
    } except GardenError as e {
        return refused(e);
    }
}

impl chat(path: str, today: str) -> int {
    if os.environ.get("OPENAI_API_KEY", "") == "" {
        print("plotkeeper: chat needs OPENAI_API_KEY in the environment", file=sys.stderr);
        return 3;
    }
    garden_path = path;
    today_text = today;
    history: list[Message] = [];
    print("Plotkeeper: ask about your garden, or tell me what to change. 'quit' or Ctrl-D ends.");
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
        if text == "" {
            continue;
        }
        if text.lower() in ["quit", "exit", "bye"] {
            break;
        }
        turn += 1;
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in assistant(text, today, history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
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
