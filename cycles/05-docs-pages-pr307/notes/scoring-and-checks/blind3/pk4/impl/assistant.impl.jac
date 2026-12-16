impl refusal(e: Exception) -> str {
    return f"Not done: {e}";
}

impl show_garden -> str {
    return describe_beds();
}

impl show_plants -> str {
    return describe_plants();
}

impl show_pairs(plant: str) -> str {
    try {
        return describe_pairs(plant);
    } except NoSuchName as e {
        return refusal(e);
    }
}

impl needs_water_today -> str {
    return describe_water(chat_today);
}

impl ready_today -> str {
    return describe_harvest(chat_today);
}

impl what_can_go_in(bed: str) -> str {
    try {
        return describe_fits(bed);
    } except NoSuchName as e {
        return refusal(e);
    }
}

impl removal_effects(plant: str, bed: str) -> str {
    try {
        return describe_affected(plant, bed);
    } except NoSuchName as e {
        return refusal(e);
    }
}

impl put_plants(plant: str, bed: str, count: int, planted_on: str, confirmed: bool) -> str {
    try {
        p = find_plant(plant);
        b = find_bed(bed);
        key = f"{p.name}|{b.name}";
        if count > room_left(b) {
            return f"Not planted: {b.name} has room for {room_left(b)} more, not {count}.";
        }
        harm = conflicts(p, b);
        if harm {
            asked_before = warned_at.get(key, -10) == turn - 1;
            if not (confirmed and asked_before) {
                if not asked_before {
                    warned_at[key] = turn;
                }
                return (
                    "This needs the user's yes first, and nothing is planted yet: "
                    + "; ".join(harm)
                    + f". Do not tell the user it cannot be done. Ask them: plant {count} {p.name} "
                        f"in {b.name} anyway? "
                    + "When they answer yes, call put_plants again with the same plant, bed and "
                        "count and confirmed true."
                );
            }
        }
        day = planted_on if planted_on.strip() != "" else chat_today.isoformat();
        pl = plant_in(p.name, b.name, count, day, True);
        save_garden();
        warned_at.pop(key, None);
        return f"Planted {pl.count} {p.name} in {b.name} on {pl.planted}. {b.name} has room for "
            f"{room_left(b)} more.";
    } except (NoSuchName, Refused) as e {
        return refusal(e);
    }
}

impl take_out(plant: str, bed: str, count: int) -> str {
    try {
        taken = unplant(plant, bed, count);
        save_garden();
        return f"Took out {taken} {find_plant(plant).name} from {find_bed(bed).name}.";
    } except (NoSuchName, Refused) as e {
        return refusal(e);
    }
}

impl record_watering(bed: str, plant: str, watered_on: str) -> str {
    try {
        day = watered_on if watered_on.strip() != "" else chat_today.isoformat();
        n = water(bed, plant, day);
        save_garden();
        return f"Recorded {n} planting{'s' if n != 1 else ''} in {find_bed(bed).name} watered on "
            f"{check_date(day)}.";
    } except (NoSuchName, Refused) as e {
        return refusal(e);
    }
}

impl create_bed(name: str, room: int) -> str {
    try {
        b = add_bed(name, room);
        save_garden();
        return f"Added {b.name}, with room for {b.room}.";
    } except Refused as e {
        return refusal(e);
    }
}

impl remove_empty_bed(name: str) -> str {
    try {
        gone = remove_bed(name);
        save_garden();
        return f"Removed {gone}.";
    } except (NoSuchName, Refused) as e {
        return refusal(e);
    }
}

impl create_plant(name: str, water_every: int, harvest_after: int) -> str {
    try {
        p = add_plant(name, water_every, harvest_after);
        save_garden();
        return f"Added {p.name}: water every {p.water_every} days, harvest after {p.harvest_after} "
            f"days.";
    } except Refused as e {
        return refusal(e);
    }
}

impl create_pair(first: str, kind: str, second: str) -> str {
    try {
        pr = add_pair(first, kind, second);
        save_garden();
        return f"Noted: {pr.first} {pr.kind} {pr.second}.";
    } except (NoSuchName, Refused) as e {
        return refusal(e);
    }
}

impl chat(today: date) -> int {
    if not os.environ.get("OPENAI_API_KEY", "") and not os.environ.get("JAC_LLM_KEY", "") {
        print("plotkeeper: chat needs OPENAI_API_KEY set to an OpenAI API key", file=sys.stderr);
        return 1;
    }
    chat_today = today;
    history: list[Message] = [];
    debug = os.environ.get("PLOTKEEPER_DEBUG", "") != "";
    print("Plotkeeper: ask about your garden, or tell me what to change. Type 'quit' to end.");
    while True {
        try {
            line = input("\nyou> ");
        } except (EOFError, KeyboardInterrupt) {
            print();
            return 0;
        }
        said = line.strip();
        if said == "" {
            continue;
        }
        if said.lower() in ["quit", "exit", "bye"] {
            return 0;
        }
        turn += 1;
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in gardener(said, today.isoformat(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif debug and event.kind == ByEventKind.TOOL_CALL {
                    print(f"[{event.tool} {event.args}]", file=sys.stderr, flush=True);
                } elif debug and event.kind == ByEventKind.TOOL_RESULT {
                    print(f"[{event.tool} -> {event.result}]", file=sys.stderr, flush=True);
                }
            }
            print();
        } except ByError as e {
            print(f"\n(no answer: {e})");
        }
    }
}
