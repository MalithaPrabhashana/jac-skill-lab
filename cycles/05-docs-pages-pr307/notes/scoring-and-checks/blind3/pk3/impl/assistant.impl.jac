impl open_garden(path: str, today: str) {
    GARDEN = load_garden(path);
    GARDEN_PATH = path;
    TODAY = today;
}

impl keep {
    if GARDEN_PATH {
        save_garden(GARDEN, GARDEN_PATH);
    }
}

impl show_garden -> list[BedView] {
    return list_beds(GARDEN);
}

impl known_plants -> list[PlantView] {
    return list_plants(GARDEN);
}

impl companion_pairs -> list[PairView] {
    return list_pairs(GARDEN);
}

impl watering_due -> list[WaterDue] {
    return needs_water(GARDEN, TODAY);
}

impl harvest_due -> list[HarvestDue] {
    return ready_to_harvest(GARDEN, TODAY);
}

impl bed_options(bed: str) -> BedFit {
    return what_fits(GARDEN, bed);
}

impl removal_impact(plant_name: str, bed: str = "") -> list[PlantingView] {
    return affected_by(GARDEN, plant_name, bed);
}

impl put_plants(bed: str, plant_name: str, count: int, confirmed: bool = False) -> str {
    try {
        v = plant(GARDEN, bed, plant_name, count, TODAY, confirmed);
    } except Clash as e {
        return f"NOT PLANTED: {e}. Tell the user which plants clash and ask whether to plant "
            f"anyway. Call put_plants again with confirmed=true only after the user says yes.";
    }
    keep();
    return f"planted {count} {v.plant} in {v.bed} on {v.planted}";
}

impl take_out(bed: str, plant_name: str, count: int = 0) -> str {
    gone = unplant(GARDEN, bed, plant_name, count);
    keep();
    return f"took {sum([v.count for v in gone])} {gone[0].plant} out of {gone[0].bed}";
}

impl record_watering(bed: str, plant_name: str = "all") -> str {
    done = mark_watered(GARDEN, bed, plant_name, TODAY);
    keep();
    return "watered " + ", ".join([f"{v.plant} in {v.bed}" for v in done]) + f" on {TODAY}";
}

impl new_bed(name: str, room: int) -> str {
    b = add_bed(GARDEN, name, room);
    keep();
    return f"added {b.name} with room for {b.room}";
}

impl drop_bed(name: str) -> str {
    b = remove_bed(GARDEN, name);
    keep();
    return f"removed {b.name} and the {b.used} plants in it";
}

impl new_plant(name: str, water_days: int, harvest_days: int) -> str {
    p = add_plant(GARDEN, name, water_days, harvest_days);
    keep();
    return f"added {p.name}: water every {p.water_days} days, harvest after {p.harvest_days}";
}

impl new_pair(first: str, relation: str, second: str) -> str {
    v = add_pair(GARDEN, first, relation, second);
    keep();
    return f"noted: {v.first} {v.relation} {v.second}";
}

impl chat(path: str) -> int {
    if not os.environ.get("OPENAI_API_KEY", "") and not os.environ.get("JAC_LLM_KEY", "") {
        print("plotkeeper chat: the assistant needs OPENAI_API_KEY set", file=sys.stderr);
        return 2;
    }
    open_garden(path, date.today().isoformat());
    history: list[Message] = [];
    print("Plotkeeper: talk about your garden. Type 'exit' or press Ctrl-D to end.");
    while True {
        try {
            line = input("you> ");
        } except EOFError {
            print();
            break;
        }
        said = line.strip();
        if not said {
            continue;
        }
        if said.lower() in ["exit", "quit", "bye"] {
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        try {
            for event in converse(said, TODAY, history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                }
            }
            print();
        } except ByError as e {
            print(f"\n(no answer: {e})");
        } except GardenError as e {
            print(f"\n(the garden refused: {e})");
        }
    }
    return 0;
}
