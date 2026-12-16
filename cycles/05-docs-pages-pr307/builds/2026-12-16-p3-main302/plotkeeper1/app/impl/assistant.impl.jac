impl garden_overview -> str {
    return show_beds();
}

impl plants_known -> str {
    return show_plants();
}

impl pairs_of(plant: str) -> str {
    return show_pairs(plant);
}

impl plantings_list(bed: str) -> str {
    return show_plantings(bed);
}

impl needs_water_today -> str {
    return show_water(today());
}

impl ready_today -> str {
    return show_harvest(today());
}

impl what_fits(bed: str) -> str {
    return show_advice(bed);
}

impl affected_if_removed(name: str, bed: str) -> str {
    return show_affected(name, bed);
}

impl plant_in_bed(bed: str, plant: str, count: int, confirmed: bool) -> str {
    b = find_bed(bed);
    p = find_plant(plant);
    bad = clashes(p, b);
    if bad and not confirmed {
        return f"NOT PLANTED: {p.name} and {', '.join(bad)} harm each other, and {b.name} already "
            f"holds {', '.join(bad)}. Tell the user and ask whether to plant it anyway.";
    }
    pl = put_in(b.name, p.name, count, "", confirmed);
    save();
    return f"Planted {planting_line(pl)}.";
}

impl new_bed(name: str, room: int) -> str {
    b = add_bed(name, room);
    save();
    return f"Added {b.name}, with room for {b.room}.";
}

impl new_plant(name: str, water_days: int, harvest_days: int) -> str {
    p = add_plant(name, water_days, harvest_days);
    save();
    return f"Added {p.name}: water every {p.water_every} day(s), ready {p.harvest_after} days "
        f"after planting.";
}

impl new_pair(first: str, relation: str, second: str) -> str {
    said = add_pair(first, relation, second);
    save();
    return f"Noted: {said}.";
}

impl remove_planting(number: int) -> str {
    said = take_out(number);
    save();
    return f"Removed {said}.";
}

impl remove_whole_bed(name: str) -> str {
    said = remove_bed(name);
    save();
    return f"Removed {said}.";
}

impl record_watering(numbers: list[int], bed: str) -> str {
    nums = list(numbers);
    if bed {
        nums.extend([pl.num for pl in plantings_in(find_bed(bed))]);
    }
    if not nums {
        return "Nothing recorded: name the plantings by number, or a bed.";
    }
    said = [planting_line(water(n)) for n in sorted(set(nums))];
    save();
    return "Watered:\n" + "\n".join(said);
}

impl chat_loop -> int {
    if not os.environ.get("OPENAI_API_KEY") and not os.environ.get("JAC_LLM_KEY") {
        print("plotkeeper: chat needs OPENAI_API_KEY set in the environment", file=sys.stderr);
        return 1;
    }
    print(
        "Plotkeeper here. Ask about your garden, or tell me what to change. Say 'bye' or press "
        "Ctrl-D to stop.",
    );
    history: list[Message] = [];
    while True {
        try {
            line = input("\nyou> ");
        } except EOFError {
            print();
            break;
        } except KeyboardInterrupt {
            print();
            break;
        }
        said = line.strip();
        if not said {
            continue;
        }
        if said.lower() in ["bye", "quit", "exit", "goodbye"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in converse(said, today().isoformat(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif event.kind == ByEventKind.TOOL_CALL {
                    print(f"[{event.tool}] ", end="", flush=True);
                }
            }
            print();
        } except ByError as e {
            print();
            print(f"plotkeeper: no answer: {e}", file=sys.stderr);
        }
    }
    print("Bye.");
    return 0;
}
