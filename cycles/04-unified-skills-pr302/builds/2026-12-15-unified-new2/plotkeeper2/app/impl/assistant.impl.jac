impl look_at_garden -> list[BedView] {
    return [
        BedView(
            name=b.name,
            room=b.room,
            free=free(b),
            plantings=[
                f"{p.count} {plant_of(p).name}, planted {p.planted}, last watered {p.watered}"
                for p in plantings_in(b)
            ],
        )
        for b in beds()
    ];
}

impl list_plants -> list[PlantView] {
    return [
        PlantView(name=p.name, water_every_days=p.water_every, days_to_harvest=p.harvest_days)
        for p in plants()
    ];
}

impl companions(plant: str) -> Companions {
    return companions_of(plant);
}

impl what_needs_water(day: str = "") -> list[str] {
    return [
        f"{describe(p)}, last watered {p.watered}, due {water_due(p)}"
        for p in needs_water(day)
    ];
}

impl what_is_ready(day: str = "") -> list[str] {
    return [f"{describe(p)}, ready since {harvest_due(p)}" for p in ready_to_harvest(day)];
}

impl what_fits(bed: str) -> BedFit {
    return fits_in(bed);
}

impl what_is_affected(plant: str, bed: str = "") -> list[str] {
    return [describe(p) for p in affected_by(plant, bed)];
}

impl add_bed(name: str, room: int) -> str {
    b = make_bed(name, room);
    keep();
    return f"added {b.name} with room for {b.room}";
}

impl remove_bed(name: str) -> str {
    named = find_bed(name).name;
    gone = drop_bed(named);
    keep();
    return f"removed {named} and its {gone} planting(s)";
}

impl add_plant(name: str, water_every_days: int, days_to_harvest: int) -> str {
    p = make_plant(name, water_every_days, days_to_harvest);
    keep();
    return f"added {p.name}";
}

impl add_relation(plant: str, kind: str, other: str) -> str {
    said = relate(plant, kind, other);
    keep();
    return said;
}

impl plant(plant: str, bed: str, count: int, day: str = "", anyway: bool = False) -> str {
    key = find_plant(plant).name + " in " + find_bed(bed).name;
    try {
        p = put(plant, bed, count, day, False);
    } except Harmful as e {
        if not anyway or warned.get(key, turn) >= turn {
            if key not in warned {
                warned[key] = turn;
            }
            raise Harmful(
                str(e)
                    + " Nothing was planted. Tell the gardener which plants clash and ask whether "
                        "to plant it anyway, "
                    + "then wait: only after they say yes in their next message may plant be "
                        "called with anyway=true.",
            );
        }
        p = put(plant, bed, count, day, True);
        del warned[key];
    }
    keep();
    return f"planted {count}; the bed now has {describe(p)}";
}

impl next_turn {
    turn += 1;
}

impl unplant(plant: str, bed: str, count: int = 0) -> str {
    took = pull(plant, bed, count);
    keep();
    return f"took out {took}";
}

impl record_watering(bed: str, plant: str = "", day: str = "") -> str {
    done = water_bed(bed, plant, day);
    keep();
    return "watered: " + ("; ".join([describe(p) for p in done]) or "nothing is planted there");
}

impl chat(show_actions: bool = False) -> int {
    history: list[Message] = [];
    print("Plotkeeper: talk about your garden. Type 'quit' or press Ctrl-D to stop.");
    while True {
        line = "";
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
        if said == "" {
            continue;
        }
        if said.lower() in ["quit", "exit", "bye"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        next_turn();
        try {
            for event in talk(said, today(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                } elif event.kind == ByEventKind.TOOL_CALL and show_actions {
                    print(f"[{event.tool} {event.args}] ", end="", flush=True);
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
