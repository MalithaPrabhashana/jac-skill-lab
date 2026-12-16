impl list_beds -> str {
    return show_beds();
}

impl look_at_bed(bed: str) -> str {
    return show_bed(bed);
}

impl list_plants -> str {
    return show_plants();
}

impl companions_of(plant: str) -> str {
    return show_companions(plant);
}

impl needing_water -> str {
    return show_water();
}

impl ready_now -> str {
    return show_harvest();
}

impl fits_in_bed(bed: str) -> str {
    return show_fits(bed);
}

impl affected_if_removed(plant: str, bed: str) -> str {
    return show_affected(plant, bed);
}

impl create_bed(name: str, capacity: int) -> str {
    b = add_bed(name, capacity);
    save_garden();
    return f"Added bed '{b.name}' with room for {plural(b.capacity, 'plant')}.";
}

impl delete_bed(name: str) -> str {
    called = find_bed(name).name;
    gone = remove_bed(name);
    save_garden();
    return f"Removed bed '{called}' and {plural(gone, 'planting')} in it.";
}

impl new_plant(name: str, water_every_days: int, days_to_harvest: int) -> str {
    k = add_plant(name, water_every_days, days_to_harvest);
    save_garden();
    return f"Added {k.name}: water every {plural(k.water_every, 'day')}, ready after "
        f"{k.days_to_harvest} days.";
}

impl new_pair(plant: str, relation: str, other: str) -> str {
    said = add_pair(plant, relation, other);
    save_garden();
    return said;
}

impl put_plant(plant: str, bed: str, count: int, planted_on: str, confirmed: bool) -> str {
    kind = find_plant(plant);
    b = find_bed(bed);
    bad = clashes(kind, b);
    if bad and not confirmed {
        said = "; ".join([f"{c.harmer} harms {c.harmed}" for c in bad]);
        return f"NOT PLANTED. In bed '{b.name}', {said}. Tell the user and ask whether to plant it "
            f"anyway.";
    }
    p = plant_in(plant, bed, count, planted_on, confirmed);
    save_garden();
    warn = " (beside a plant it does not get on with, as the user chose)" if bad else "";
    return f"Planted {plural(count, kind.name)} in {b.name} on {p.planted}{warn}.";
}

impl take_out(plant: str, bed: str, count: int) -> str {
    kind = find_plant(plant);
    b = find_bed(bed);
    taken = unplant(plant, bed, count);
    save_garden();
    return f"Took {plural(taken, kind.name)} out of {b.name}.";
}

impl mark_watered(bed: str, plant: str, watered_on: str) -> str {
    done = record_watering(bed, plant, watered_on);
    save_garden();
    return f"Recorded watering for {plural(done, 'planting')}.";
}

impl has_key -> bool {
    return bool(os.environ.get("OPENAI_API_KEY", "") or os.environ.get("JAC_LLM_KEY", ""));
}

impl chat -> int {
    if not has_key() {
        print("plotkeeper: chat needs an OpenAI API key in OPENAI_API_KEY", file=sys.stderr);
        return 1;
    }
    print(
        "Plotkeeper here. Ask about your garden, or tell me what to change. Type 'quit' to stop."
    );
    history: list[Message] = [];
    forever {
        try {
            line = input("\nyou> ").strip();
        } except (EOFError, KeyboardInterrupt) {
            print();
            break;
        }
        if not line {
            continue;
        }
        if line.lower() in ["quit", "exit", "bye"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in gardener(line, today_iso(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                }
            }
            print();
        } except ByError as e {
            print();
            print(f"plotkeeper: the assistant could not answer: {e}", file=sys.stderr);
        } except KeyboardInterrupt {
            print();
            print("(stopped)");
        }
    }
    return 0;
}
