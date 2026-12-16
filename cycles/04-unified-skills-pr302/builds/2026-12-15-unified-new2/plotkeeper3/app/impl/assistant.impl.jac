impl list_beds -> str {
    return beds_text();
}

impl list_plants -> str {
    return plants_text();
}

impl list_pairs(plant: str = "") -> str {
    return pairs_text(plant);
}

impl list_plantings(bed: str = "") -> str {
    return plantings_text(bed);
}

impl water_today -> str {
    return water_text();
}

impl harvest_today -> str {
    return harvest_text();
}

impl what_fits(bed: str) -> str {
    return fits_text(bed);
}

impl companions_of(plant: str) -> str {
    return companions_text(plant);
}

impl affected_if_removed(plant: str, bed: str = "") -> str {
    return affected_text(plant, bed);
}

impl add_new_bed(name: str, room: int) -> str {
    b = add_bed(name, room);
    return f"added {b.name} with room for {b.room}";
}

impl remove_empty_bed(name: str) -> str {
    called = find_bed(name).name;
    remove_bed(name);
    return f"removed {called}";
}

impl add_new_plant(name: str, water_every: int, harvest_after: int) -> str {
    p = add_plant(name, water_every, harvest_after);
    return f"added {p.name}: water every {p.water_every} days, ready after {p.harvest_after} days";
}

impl add_new_pair(first: str, kind: str, second: str) -> str {
    return "noted: " + add_pair(first, kind, second);
}

impl forget_pair(first: str, kind: str, second: str) -> str {
    return "forgot: " + remove_pair(first, kind, second);
}

impl plant_in_bed(plant: str, bed: str, count: int, anyway: bool = False) -> str {
    pl = plant_in(plant, bed, count, "", anyway);
    b = bed_of(pl);
    return f"planted {count} {plant_of(pl).name} in {b.name}; {b.name} now has {used_room(b)} of "
        f"{b.room} places used";
}

impl remove_from_bed(plant: str, bed: str, count: int = 0) -> str {
    n = remove_from(bed, plant, count);
    return f"removed {n} {find_plant(plant).name} from {find_bed(bed).name}";
}

impl record_watering_done(bed: str, plant: str = "") -> str {
    n = record_watering(bed, plant, "");
    return f"recorded watering of {n} planting(s) in {find_bed(bed).name}";
}

impl answer(message: str, history: list[Message]) -> bool {
    try {
        for event in converse(message, today().isoformat(), history) {
            if event.kind == ByEventKind.TEXT {
                print(event.text, end="", flush=True);
            } elif event.kind == ByEventKind.TOOL_CALL and event.tool in CHANGES {
                print(f"\n  [{event.tool} {event.args}]", flush=True);
            }
        }
        print();
        return True;
    } except ByError as e {
        print(f"\nplotkeeper: the assistant could not answer: {e}", file=sys.stderr);
        return False;
    }
}

impl chat -> int {
    if not os.environ.get("OPENAI_API_KEY", "") {
        print("plotkeeper: chat needs OPENAI_API_KEY set in the environment", file=sys.stderr);
        return 1;
    }
    history: list[Message] = [];
    print("Plotkeeper. Ask about your garden or tell me what to change. Type 'quit' to end.");
    forever {
        try {
            line = input("\nyou> ").strip();
        } except EOFError {
            print();
            return 0;
        }
        if not line {
            continue;
        }
        if line.lower() in ["quit", "exit", "bye"] {
            return 0;
        }
        print("plotkeeper> ", end="", flush=True);
        answer(line, history);
    }
}
