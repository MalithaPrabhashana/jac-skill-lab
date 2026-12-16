impl saved(text: str) -> str {
    save_garden(GARDEN_AT);
    return text;
}

impl look_at_garden -> str {
    return show_beds();
}

impl list_plants -> str {
    return show_plants();
}

impl list_pairs(plant: str) -> str {
    return show_pairs(plant);
}

impl needing_water -> str {
    return show_water(TODAY);
}

impl ready_for_harvest -> str {
    return show_harvest(TODAY);
}

impl what_can_go_in(bed: str) -> str {
    return show_fit(bed);
}

impl if_removed(plant: str, bed: str) -> str {
    return show_affected(plant, bed);
}

impl plant_in_bed(bed: str, plant: str, count: int, go_ahead: bool) -> str {
    try {
        made = sow(bed, plant, count, TODAY, go_ahead);
    } except HarmWarning as e {
        return f"NOT PLANTED: {e}. Tell the user and ask whether to plant it anyway.";
    }
    where = bed_of(made);
    return saved(
        f"Planted {plural(count, plant_of(made).name)} in {where.name} on {TODAY.isoformat()}; "
        f"room for {room_left(where)} more.",
    );
}

impl take_out(bed: str, plant: str, count: int) -> str {
    what = find_plant(plant).name;
    where = find_bed(bed).name;
    taken = unplant(bed, plant, count);
    return saved(f"Took {plural(taken, what)} out of {where}.");
}

impl create_bed(name: str, size: int) -> str {
    made = add_bed(name, size);
    return saved(f"Added {made.name}, with room for {plural(made.size, 'plant')}.");
}

impl change_bed_size(bed: str, size: int) -> str {
    changed = resize_bed(bed, size);
    return saved(f"{changed.name} now has room for {plural(changed.size, 'plant')}.");
}

impl delete_bed(bed: str) -> str {
    name = find_bed(bed).name;
    gone = remove_bed(name);
    return saved(f"Removed {name}" + (f" and the {plural(gone, 'plant')} in it." if gone else "."));
}

impl create_plant(name: str, water_every: int, harvest_after: int) -> str {
    made = add_plant(name, water_every, harvest_after);
    return saved(
        f"Added {made.name}: water every {plural(made.water_every, 'day')}, ready "
        f"{plural(made.harvest_after, 'day')} after planting.",
    );
}

impl record_pair(plant: str, relation: str, other: str) -> str {
    pair = add_pair(plant, relation, other);
    return saved(f"Noted: {pair.helper} {pair.relation} {pair.other}.");
}

impl record_watering(bed: str, plant: str) -> str {
    done = mark_watered(bed, plant, TODAY);
    where = find_bed(bed).name;
    if not done {
        return f"{where} has nothing planted to water.";
    }
    return saved(
        f"Recorded {where} as watered today: "
            + ", ".join([plural(p.count, plant_of(p).name) for p in done])
            + ".",
    );
}

impl rules(today: date) -> str {
    return f"""You are Plotkeeper, a friendly gardening assistant the user talks to in a terminal. Today is {today.isoformat()} ({today.strftime('%A')}).

The user's vegetable garden is what your tools say it is. Read it with the tools before you answer a question about it, and never guess what is planted.

Rules:
1. Change the garden only when the user asks for that change. Never plant, take out, add, remove, resize, water or record anything the user did not ask for, not even to tidy up or to make a request fit. A question is answered with the reading tools alone.
2. If a request to change the garden is unclear, ask one short question and change nothing until it is answered: when no bed is named (or the name could be more than one bed), ask which bed and list the beds; when no number is given for planting, ask how many ("a tomato" means 1); when a plant or bed the user names does not exist, say so and ask, and do not create one unless the user asks you to.
3. To plant, call plant_in_bed with go_ahead false. If it answers NOT PLANTED because of a harmful neighbour, tell the user which plant harms which and ask whether to plant it anyway. Call it again with go_ahead true only after the user says yes to that warning. If they say no, leave the bed as it is.
4. When a tool fails, tell the user what it said in plain words.
5. Answer briefly, in plain text for a terminal: short sentences or a short list, no tables, no markdown headings. After a change, say what you changed.""";
}

impl tool_note(name: str, args: any) -> str {
    shown: list[str] = [];
    if args is not None {
        for (k, v) in dict(args).items() {
            shown.append(f"{k}={v}");
        }
    }
    note = f"[{name}" + (" " + ", ".join(shown) if shown else "") + "]";
    if sys.stdout.isatty() {
        return f"\x1b[2m{note}\x1b[0m";
    }
    return note;
}

impl has_key -> bool {
    return bool(
        os.environ.get("OPENAI_API_KEY", "")
            or os.environ.get("JAC_LLM_KEY", "")
            or os.environ.get("JAC_LLM_ADDRESS", ""),
    );
}

impl chat(path: str, today: date) -> int {
    if not has_key() {
        print(
            "plotkeeper: chat needs an OpenAI API key in OPENAI_API_KEY",
            file=sys.stderr,
            flush=True,
        );
        return 1;
    }
    open_garden(path, today);
    instructions = rules(today);
    history: list[Message] = [];
    print(
        "Plotkeeper here. Ask about your garden or tell me what to change. Type 'quit' to leave.",
        flush=True,
    );
    forever {
        try {
            line = input("\nyou> ");
        } except EOFError {
            print(flush=True);
            break;
        } except KeyboardInterrupt {
            print(flush=True);
            break;
        }
        said = line.strip();
        if not said {
            continue;
        }
        if said.lower() in QUIT_WORDS {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in converse(said, history, instructions) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif event.kind == ByEventKind.TOOL_CALL {
                    print(tool_note(event.tool, event.args), flush=True);
                }
            }
            print(flush=True);
        } except ByError as e {
            print(flush=True);
            print(f"plotkeeper: no answer: {e}", file=sys.stderr, flush=True);
        } except KeyboardInterrupt {
            print("\n(stopped)", flush=True);
        }
    }
    print("Goodbye.", flush=True);
    return 0;
}

impl open_garden(path: str, today: date) {
    GARDEN_AT = path;
    TODAY = today;
    load_garden(path);
}
