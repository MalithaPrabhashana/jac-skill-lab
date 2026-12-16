impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(prog="plotkeeper", description=ABOUT, epilog=EPILOG);
    sub = p.add_subparsers(dest="command", metavar="COMMAND", required=True);

    c = sub.add_parser(
        "beds",
        help="list the beds and how full they are",
        description="List every bed, with how many plants it holds and its room.",
    );
    c = sub.add_parser(
        "bed",
        help="show what is planted in one bed",
        description="Show one bed: what is planted there, how many, and when.",
    );
    c.add_argument("bed", help="the bed's name, such as 'bed 2' or '2'");
    c = sub.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    c.add_argument("name", help="the bed's name");
    c.add_argument("room", type=int, help="how many plants it has room for");
    c = sub.add_parser(
        "remove-bed",
        help="remove a bed and what is planted in it",
        description="Remove a bed, and every planting in it.",
    );
    c.add_argument("bed", help="the bed's name");

    c = sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant, with its days between watering and its days to harvest.",
    );
    c = sub.add_parser(
        "add-plant", help="add a plant", description="Add a plant the garden can grow."
    );
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument("water_every", type=int, metavar="WATER_EVERY", help="days between watering");
    c.add_argument(
        "harvest_after", type=int, metavar="HARVEST_AFTER", help="days from planting to harvest"
    );

    c = sub.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List the pairs of plants that help or harm each other when they share a bed.",
    );
    c.add_argument("plant", nargs="?", default="", help="only the pairs this plant is in");
    c = sub.add_parser(
        "add-pair",
        help="say that one plant helps or harms another",
        description="Record that one plant helps, or harms, another when they share a bed. "
            "Example: plotkeeper add-pair basil helps tomato",
    );
    c.add_argument("first", help="the plant that helps or harms");
    c.add_argument("how", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", help="the plant it helps or harms");

    c = sub.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant that harms, or is harmed by, "
            "something already in the bed is refused unless --anyway is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=1, help="how many (default 1)");
    c.add_argument(
        "--on",
        metavar="DATE",
        default="",
        help="the day it was planted, YYYY-MM-DD (default today)",
    );
    c.add_argument(
        "--anyway",
        action="store_true",
        help="plant it even next to a plant it harms or is harmed by",
    );
    c = sub.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take a plant out of a bed: all of it, or --count of them.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("--count", type=int, default=0, help="how many to take out (default all)");
    c = sub.add_parser(
        "plantings", help="list everything planted", description="List every planting in every bed."
    );
    c = sub.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        description="Record that a bed, or one plant in it, was watered.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every plant in the bed)"
    );
    c.add_argument(
        "--on",
        metavar="DATE",
        default="",
        help="the day it was watered, YYYY-MM-DD (default today)",
    );

    c = sub.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those whose days between watering "
            "have passed since they were last watered, or planted.",
    );
    c.add_argument(
        "--on", metavar="DATE", default="", help="ask about this day instead, YYYY-MM-DD"
    );
    c = sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed since they were planted.",
    );
    c.add_argument(
        "--on", metavar="DATE", default="", help="ask about this day instead, YYYY-MM-DD"
    );
    c = sub.add_parser(
        "fits",
        help="what can go in a bed, given what is already there",
        description="List the plants that can go in a bed without harming, or being harmed by, "
            "what is already there; the ones that help or are helped first. Also says how much "
            "room is left, and which plants to keep out.",
    );
    c.add_argument("bed", help="the bed's name");
    c = sub.add_parser(
        "neighbours",
        help="what can go next to a plant",
        description="List the plants that grow well, badly, or with no known effect next to a "
            "plant.",
    );
    c.add_argument("plant", help="the plant's name");
    c = sub.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="List every planting the plant helps, every planting those help, and so on, in "
            "the beds they share: what would lose a helper if the plant were removed.",
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument("--bed", default="", help="only the plant in this bed (default every bed)");
    c = sub.add_parser(
        "chat",
        help="talk to the gardening assistant",
        description="Start a conversation with the assistant, which reads and changes the garden "
            "when asked. It needs OPENAI_API_KEY in the environment. Type 'exit' or press Ctrl-D "
            "to end.",
    );

    return p;
}

impl day_or_today(given: str) -> str {
    return given or today_text();
}

impl perform(args: any, path: str) -> str {
    command: str = args.command;
    match command {
        case "beds":
            return show_beds();
        case "bed":
            return show_bed(args.bed);
        case "add-bed":
            b = add_bed(args.name, args.room);
            save(path);
            return f"Added {b.name}, with room for {b.room}.";
        case "remove-bed":
            gone = remove_bed(args.bed);
            save(path);
            return f"Removed {gone} and what was planted in it.";
        case "plants":
            return show_plants();
        case "add-plant":
            p = add_plant(args.name, args.water_every, args.harvest_after);
            save(path);
            return f"Added {p.name}: water every {p.water_every} days, ready {p.harvest_after} "
                f"days after planting.";
        case "pairs":
            return show_pairs(args.plant);
        case "add-pair":
            said = add_pair(args.first, args.how, args.second);
            save(path);
            return f"Noted: {said}.";
        case "plant":
            made = plant_in(args.bed, args.plant, args.count, day_or_today(args.on), args.anyway);
            save(path);
            return f"Planted. {describe_planting(made)}.";
        case "unplant":
            taken = remove_planting(args.bed, args.plant, args.count);
            save(path);
            return f"Took out {taken} {find_plant(args.plant).name} from {find_bed(args.bed).name}.";
        case "plantings":
            return show_plantings();
        case "watered":
            done = mark_watered(args.bed, args.plant, day_or_today(args.on));
            save(path);
            return "\n".join([f"Watered: {describe_planting(p)}" for p in done])
                or "Nothing there to water.";
        case "water":
            return water_text(parse_day(day_or_today(args.on)));
        case "harvest":
            return harvest_text(parse_day(day_or_today(args.on)));
        case "fits":
            return fits_text(args.bed);
        case "neighbours":
            return neighbours_text(args.plant);
        case "affected":
            return affected_text(args.plant, args.bed);
    }
    raise BadValue(f"unknown command {command}");
}

impl run_cli(argv: list[str], path: str) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else 0;
    }
    try {
        load(path);
        if args.command == "chat" {
            return chat(path);
        }
        print(perform(args, path));
        return 0;
    } except NotFound as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except HarmfulNeighbours as e {
        print(f"plotkeeper: {e}. Use --anyway to plant it regardless.", file=sys.stderr);
        return 1;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except BadValue as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 2;
    }
}
