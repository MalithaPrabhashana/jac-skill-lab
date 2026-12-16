impl guard(work: Callable[[], str]) -> str {
    try {
        return work();
    } except NotFound as e {
        return f"ERROR (wrong name): {e}";
    } except Refused as e {
        return f"ERROR (refused): {e}";
    }
}

impl changed(text: str) -> str {
    save(garden_path);
    return text;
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

impl what_needs_water -> str {
    return guard(lambda -> str { show_water(today()) });
}

impl what_is_ready -> str {
    return guard(lambda -> str { show_harvest(today()) });
}

impl what_fits(bed: str) -> str {
    return guard(lambda -> str { show_fits(bed) });
}

impl removal_effects(plant: str, bed: str) -> str {
    return guard(lambda -> str { show_affected(plant, bed) });
}

impl add_new_bed(name: str, room: int) -> str {
    return guard(
        lambda -> str {
            b = add_bed(name, room);
            return changed(f"Added bed '{b.name}' with room for {b.room}.");
        },
    );
}

impl remove_empty_bed(name: str) -> str {
    return guard(
        lambda -> str {
            gone = remove_bed(name);
            return changed(f"Removed bed '{gone.name}'.");
        },
    );
}

impl add_new_plant(name: str, water_every: int, harvest_after: int) -> str {
    return guard(
        lambda -> str {
            p = add_plant(name, water_every, harvest_after);
            return changed(
                f"Added plant '{p.name}': water every {p.water_every} days, ready after "
                f"{p.harvest_after} days.",
            );
        },
    );
}

impl add_pair(plant: str, kind: str, other: str) -> str {
    return guard(
        lambda -> str {
            r = relate(plant, kind, other);
            return changed(f"Noted: {r.a} {r.kind} {r.b}.");
        },
    );
}

impl plant_in_bed(plant: str, bed: str, count: int, planted: str, confirmed: bool) -> str {
    return guard(
        lambda -> str {
            p = find_plant(plant);
            b = find_bed(bed);
            key = f"{p.name}|{b.name}";
            agreed = confirmed and key in warned and warned[key] < turn;
            try {
                done = put(p.name, b.name, count, planted or today(), agreed);
            } except Conflict as e {
                warned[key] = turn;
                return f"NOT PLANTED yet: {e}. Warn the user and ask whether to plant it anyway; "
                    f"call again with confirmed=true once they say yes.";
            }
            warned.pop(key, None);
            return changed(f"Planted: {describe_planting(done)}.");
        },
    );
}

impl remove_from_bed(plant: str, bed: str, count: int) -> str {
    return guard(
        lambda -> str {
            n = take(plant, bed, count);
            return changed(f"Removed {n} {find_plant(plant).name} from {find_bed(bed).name}.");
        },
    );
}

impl record_watering(bed: str, plant: str) -> str {
    return guard(
        lambda -> str {
            done = water(bed, plant, today());
            return changed("\n".join([f"Watered {describe_planting(p)}." for p in done]));
        },
    );
}

impl say_turn(message: str, history: list[Message]) {
    turn += 1;
    try {
        for event in reply(message, today(), history) {
            if event.kind == ByEventKind.TEXT {
                sys.stdout.write(event.text);
                sys.stdout.flush();
            }
        }
        print();
    } except ByError as e {
        print(f"\n(no answer: {e})");
    }
}

impl chat(path: str) -> int {
    garden_path = path;
    if not os.environ.get("OPENAI_API_KEY", "") {
        print("plotkeeper: chat needs OPENAI_API_KEY set in the environment", file=sys.stderr);
        return 1;
    }
    print(
        "Plotkeeper here. Ask about your garden, or tell me what to change. 'quit' ends the chat."
    );
    history: list[Message] = [];
    forever {
        try {
            line = input("you> ");
        } except (EOFError, KeyboardInterrupt) {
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
        sys.stdout.write("plotkeeper> ");
        sys.stdout.flush();
        say_turn(text, history);
    }
    return 0;
}
