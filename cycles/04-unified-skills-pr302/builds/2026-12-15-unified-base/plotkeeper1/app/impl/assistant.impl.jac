impl key_for(bed: str, plant: str) -> str {
    return find_bed(bed).name + "|" + find_plant(plant).name;
}

impl start_turn {
    may_confirm.clear();
    may_confirm.update(warned);
    warned.clear();
}

impl kept(said: str) -> str {
    save(kept_in);
    return said;
}

impl list_beds -> str {
    return show_beds() + "\n\nPlantings:\n" + show_plantings();
}

impl bed_details(bed: str) -> str {
    return show_bed(bed);
}

impl list_plants -> str {
    return show_plants();
}

impl list_pairs(plant: str) -> str {
    return show_pairs(plant);
}

impl needs_water_today -> str {
    return water_text(parse_day(today_text()));
}

impl ready_today -> str {
    return harvest_text(parse_day(today_text()));
}

impl what_fits(bed: str) -> str {
    return fits_text(bed);
}

impl next_to(plant: str) -> str {
    return neighbours_text(plant);
}

impl removal_effects(plant: str, bed: str) -> str {
    return affected_text(plant, bed);
}

impl check_planting(bed: str, plant: str, count: int) -> str {
    b = find_bed(bed);
    p = find_plant(plant);
    room = b.room - used(b);
    said = [f"{b.name} has room for {room} more."];
    if count > room {
        said.append(f"{count} {p.name} will not fit.");
    }
    trouble = harmful_neighbours(b, p);
    if trouble {
        warned.add(key_for(bed, plant));
        said.append(f"Warning: {'; '.join(trouble)}. Ask the user whether to plant it anyway.");
    } else {
        said.append(f"Nothing in {b.name} clashes with {p.name}.");
    }
    return " ".join(said);
}

impl plant_in_bed(bed: str, plant: str, count: int, confirmed_harm: bool) -> str {
    pair = key_for(bed, plant);
    try {
        made = plant_in(bed, plant, count, today_text(), confirmed_harm and pair in may_confirm);
    } except HarmfulNeighbours as e {
        warned.add(pair);
        return f"NOTHING WAS PLANTED. Warning: {e}. Tell the user and ask whether to plant it "
            f"anyway.";
    }
    return kept(f"Planted. {describe_planting(made)}.");
}

impl take_out(bed: str, plant: str, count: int) -> str {
    taken = remove_planting(bed, plant, count);
    return kept(f"Took out {taken} {find_plant(plant).name} from {find_bed(bed).name}.");
}

impl record_watering(bed: str, plant: str) -> str {
    done = mark_watered(bed, plant, today_text());
    return kept(
        "\n".join([f"Watered: {describe_planting(p)}" for p in done]) or "Nothing there to water."
    );
}

impl new_bed(name: str, room: int) -> str {
    b = add_bed(name, room);
    return kept(f"Added {b.name}, with room for {b.room}.");
}

impl delete_bed(bed: str) -> str {
    gone = remove_bed(bed);
    return kept(f"Removed {gone} and everything planted in it.");
}

impl new_plant(name: str, water_every: int, harvest_after: int) -> str {
    p = add_plant(name, water_every, harvest_after);
    return kept(
        f"Added {p.name}: water every {p.water_every} days, ready {p.harvest_after} days after "
        f"planting.",
    );
}

impl new_pair(first: str, how: str, second: str) -> str {
    said = add_pair(first, how, second);
    return kept(f"Noted: {said}.");
}

impl chat(path: str) -> int {
    kept_in = path;
    if not (os.environ.get("OPENAI_API_KEY", "") or os.environ.get("JAC_LLM_KEY", "")) {
        print(
            "plotkeeper: the assistant needs OPENAI_API_KEY set in the environment", file=sys.stderr
        );
        return 1;
    }
    history: list[Message] = [];
    print("Plotkeeper here. Ask about your garden, or tell me what to change. Type 'exit' to end.");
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
        text = line.strip();
        if not text {
            continue;
        }
        if text.lower() in ["exit", "quit", "bye"] {
            break;
        }
        start_turn();
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in converse(text, today_text(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                }
            }
            print();
        } except ByError as e {
            print(f"\n(the assistant could not answer: {e})");
        } except KeyboardInterrupt {
            print("\n(stopped)");
        }
    }
    return 0;
}

impl test_garden(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    sample_garden();
    kept_in = path;
    return path;
}
