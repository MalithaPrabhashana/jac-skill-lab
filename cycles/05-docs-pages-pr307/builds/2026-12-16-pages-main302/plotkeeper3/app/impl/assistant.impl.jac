impl keep {
    if kept_at {
        save(kept_at);
    }
}

impl failed(e: Exception) -> str {
    return f"Not done: {e}";
}

impl list_beds -> str {
    return show_beds();
}

impl list_plants -> str {
    return show_plants();
}

impl plant_pairs(plant: str) -> str {
    try {
        return show_pairs(plant);
    } except UnknownName as e {
        return failed(e);
    }
}

impl needs_water_today -> str {
    return show_water(on_day);
}

impl ready_today -> str {
    return show_harvest(on_day);
}

impl what_fits(bed: str) -> str {
    try {
        return show_fits(bed);
    } except UnknownName as e {
        return failed(e);
    }
}

impl removing_affects(plant: str, bed: str) -> str {
    try {
        return show_affected(plant, bed);
    } except UnknownName as e {
        return failed(e);
    }
}

impl plant_in_bed(plant: str, bed: str, count: int, confirmed_harm: bool) -> str {
    try {
        p = find_plant(plant);
        b = find_bed(bed);
        bad = conflicts(p, b);
        key = f"{p.name}|{b.name}";
        if bad {
            if not confirmed_harm or warned.get(key, turn) >= turn {
                if key not in warned {
                    warned[key] = turn;
                }
                return f"Not planted yet: {p.name} and {', '.join(bad)} harm each other, and "
                    f"{b.name} has {', '.join(bad)}. Tell the user this and ask whether to plant "
                    f"anyway; plant only if they say yes in their next message.";
            }
        }
        made = put(plant, bed, count, on_day, True);
        warned.pop(key, None);
        keep();
        return f"Planted {count} {p.name} in {b.name} on {made.planted}. {b.name} now has "
            f"{used(b)} of {b.room} places used.";
    } except (UnknownName, Refused) as e {
        return failed(e);
    }
}

impl remove_plants(plant: str, bed: str, count: int) -> str {
    try {
        many: int | None = count if count > 0 else None;
        n = take_out(plant, bed, many);
        keep();
        return f"Took {n} {find_plant(plant).name} out of {find_bed(bed).name}.";
    } except (UnknownName, Refused) as e {
        return failed(e);
    }
}

impl record_watered(bed: str, plant: str) -> str {
    try {
        n = record_watering(bed, plant, on_day);
        keep();
        return f"Recorded that {n} planting(s) in {find_bed(bed).name} were watered today.";
    } except (UnknownName, Refused) as e {
        return failed(e);
    }
}

impl new_bed(name: str, room: int) -> str {
    try {
        b = add_bed(name, room);
        keep();
        return f"Added {b.name}, with room for {b.room}.";
    } except Refused as e {
        return failed(e);
    }
}

impl drop_bed(name: str) -> str {
    try {
        gone = remove_bed(name);
        keep();
        return f"Removed {gone} and everything in it.";
    } except UnknownName as e {
        return failed(e);
    }
}

impl new_plant(name: str, water_every: int, harvest_after: int) -> str {
    try {
        p = add_plant(name, water_every, harvest_after);
        keep();
        return f"Added {p.name}: water every {p.water_every} days, harvest after {p.harvest_after} "
            f"days.";
    } except Refused as e {
        return failed(e);
    }
}

impl new_pair(plant: str, how: str, other: str) -> str {
    try {
        said = add_pair(plant, how, other);
        keep();
        return f"Noted: {said}.";
    } except (UnknownName, Refused) as e {
        return failed(e);
    }
}

impl chat(path: str, day: str) -> int {
    if not (os.environ.get("OPENAI_API_KEY", "") or os.environ.get("JAC_LLM_KEY", "")) {
        print("plotkeeper: chat needs OPENAI_API_KEY set to an OpenAI API key", file=sys.stderr);
        return 2;
    }
    kept_at = path;
    on_day = day;
    history: list[Message] = [];
    print("Plotkeeper here. Ask about your garden, or tell me what to change. 'quit' ends.");
    while True {
        print("\nyou> ", end="", flush=True);
        line = sys.stdin.readline();
        if not line {
            print();
            break;
        }
        text = line.strip();
        if not text {
            continue;
        }
        if text.lower() in ["quit", "exit", "bye"] {
            break;
        }
        turn += 1;
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in assistant(text, day, history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                }
            }
            print();
        } except ByError as e {
            print(f"\n(no answer: {e})");
        }
    }
    return 0;
}
