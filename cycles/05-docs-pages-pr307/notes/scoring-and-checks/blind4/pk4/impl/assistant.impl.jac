impl outcome(done: Callable[[], str]) -> str {
    try {
        said = done();
    } except Clash as e {
        return f"NOT PLANTED: {e}. Tell the user this and ask whether to plant it anyway.";
    } except GardenError as e {
        return f"NOT DONE: {e}";
    }
    save_garden();
    return said;
}

impl list_beds -> str {
    return describe_beds();
}

impl list_plants -> str {
    return describe_plants();
}

impl list_pairs(plant_name: str) -> str {
    try {
        return describe_pairs(plant_name);
    } except GardenError as e {
        return f"NOT FOUND: {e}";
    }
}

impl needs_water_today -> str {
    return describe_water(chat_today);
}

impl harvest_ready -> str {
    return describe_harvest(chat_today);
}

impl what_can_go_in(bed_name: str) -> str {
    try {
        said = describe_fits(bed_name);
        bed = find_bed(bed_name).name;
        for plant in clashing_plants(bed_name) {
            warned.add(f"{bed}|{plant}");
        }
        return said;
    } except GardenError as e {
        return f"NOT FOUND: {e}";
    }
}

impl affected_if_removed(plant_name: str, bed_name: str) -> str {
    try {
        return describe_affected(plant_name, bed_name);
    } except GardenError as e {
        return f"NOT FOUND: {e}";
    }
}

impl create_bed(name: str, room: int) -> str {
    return outcome(
        lambda -> str {
            bed = add_bed(name, room);
            return f"Added {bed.name}, with room for {bed.room} plants.";
        },
    );
}

impl delete_bed(name: str) -> str {
    return outcome(
        lambda -> str {
            gone = remove_bed(name);
            return f"Removed {name} and {plural(gone, 'planting')} in it.";
        },
    );
}

impl change_bed_room(name: str, room: int) -> str {
    return outcome(
        lambda -> str {
            bed = resize_bed(name, room);
            return f"{bed.name} now has room for {bed.room} plants.";
        },
    );
}

impl teach_plant(name: str, water_days: int, harvest_days: int) -> str {
    return outcome(
        lambda -> str {
            p = add_plant(name, water_days, harvest_days);
            return f"Added {p.name}: water every {p.water_days} days, harvest after "
                f"{p.harvest_days} days.";
        },
    );
}

impl record_pair(first: str, relation: str, second: str) -> str {
    if relation not in ["helps", "harms"] {
        return "NOT DONE: relation must be 'helps' or 'harms'";
    }
    return outcome(
        lambda -> str { return "Noted: " + add_pair(first, relation == "helps", second); }
    );
}

impl plant_in_bed(
    bed_name: str, plant_name: str, count: int, planted_on: str, confirmed: bool
) -> str {
    try {
        bed = find_bed(bed_name);
        plant = find_plant(plant_name);
    } except GardenError as e {
        return f"NOT DONE: {e}";
    }
    on = chat_today;
    if planted_on {
        try {
            on = date.fromisoformat(planted_on);
        } except ValueError {
            return f"NOT DONE: '{planted_on}' is not a date in the form YYYY-MM-DD";
        }
    }
    key = f"{bed.name}|{plant.name}";
    anyway = confirmed and key in warned;
    said = outcome(
        lambda -> str {
            return "Planted "
                + describe_planting(plant_in(bed.name, plant.name, count, on, anyway))
                + ".";
        },
    );
    if said.startswith("NOT PLANTED") {
        warned.add(key);
        if confirmed {
            return said
                + " (It was not planted: ask the user first, then call again with confirmed true.)";
        }
    }
    return said;
}

impl take_out(bed_name: str, plant_name: str) -> str {
    return outcome(
        lambda -> str {
            n = unplant(bed_name, plant_name);
            return f"Took {n} {find_plant(plant_name).name} out of {find_bed(bed_name).name}.";
        },
    );
}

impl record_watering(bed_name: str, plant_name: str) -> str {
    return outcome(
        lambda -> str {
            n = water(bed_name, plant_name, chat_today);
            return f"Watered {plural(n, 'planting')} in {find_bed(bed_name).name} today.";
        },
    );
}

impl chat(today: date) -> int {
    if not os.environ.get("OPENAI_API_KEY", "") and not os.environ.get("JAC_LLM_KEY", "") {
        print("plotkeeper: chat needs OPENAI_API_KEY set in the environment", file=sys.stderr);
        return 1;
    }
    chat_today = today;
    history: list[Message] = [];
    print("Plotkeeper here. Ask about your garden, or tell me what to change. Type 'quit' to end.");
    forever {
        try {
            line = input("\nyou> ");
        } except EOFError {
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
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in converse(text, today.isoformat(), history) {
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
