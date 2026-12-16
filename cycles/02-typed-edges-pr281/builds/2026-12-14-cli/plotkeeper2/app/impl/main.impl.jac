impl build_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and what needs water.",
        epilog=EPILOG,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    commands = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");

    commands.add_parser(
        "beds",
        help="list the beds and what is in them",
        description="List every bed, how full it is, and its plantings.",
    );

    p = commands.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    p.add_argument("name", help="the bed's name, such as 'bed 1'");
    p.add_argument("size", type=int, help="how many plants it has room for");

    p = commands.add_parser(
        "remove-bed",
        help="remove a bed and its plantings",
        description="Remove a bed, and everything planted in it.",
    );
    p.add_argument("name", help="the bed's name");

    commands.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant, with its days between watering and its days to harvest.",
    );

    p = commands.add_parser(
        "add-plant", help="teach the garden a new plant", description="Add a kind of plant."
    );
    p.add_argument("name", help="the plant's name, such as 'kale'");
    p.add_argument(
        "--water-every", type=int, required=True, metavar="DAYS", help="days between watering"
    );
    p.add_argument(
        "--harvest-after",
        type=int,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );

    p = commands.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List the pairs of plants that help or harm each other when they share a bed.",
    );
    p.add_argument("plant", nargs="?", default="", help="only the pairs this plant is in");

    p = commands.add_parser(
        "add-pair",
        help="record that two plants help or harm each other",
        description="Record that two plants help, or harm, each other when they share a bed.",
    );
    p.add_argument("first", help="a plant");
    p.add_argument("second", help="another plant");
    p.add_argument(
        "relation", choices=["helps", "harms"], help="whether they help or harm each other"
    );

    p = commands.add_parser(
        "plantings", help="list the plantings", description="List every planting, or one bed's."
    );
    p.add_argument("--bed", default="", help="only this bed's plantings");

    p = commands.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant is not put next to a plant it "
            "harms unless --force is given.",
    );
    p.add_argument("plant", help="the plant, such as 'tomato'");
    p.add_argument("bed", help="the bed, such as 'bed 2'");
    p.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    p.add_argument(
        "--date", default="", metavar="YYYY-MM-DD", help="when it was planted (default today)"
    );
    p.add_argument("--force", action="store_true", help="plant it even next to a plant it harms");

    p = commands.add_parser(
        "remove",
        help="take a planting out",
        description="Take a planting out of its bed, by its number.",
    );
    p.add_argument(
        "id", type=int, metavar="PLANTING", help="the planting's number, as `plantings` shows it"
    );

    p = commands.add_parser(
        "watered",
        help="record a watering",
        description="Record that plantings were watered today: by number, by bed, or everything "
            "that was due.",
    );
    p.add_argument("ids", type=int, nargs="*", metavar="PLANTING", help="the plantings' numbers");
    p.add_argument("--bed", default="", help="every planting in this bed");
    p.add_argument("--all-due", action="store_true", help="everything that needed water today");

    commands.add_parser(
        "water",
        help="what needs water today",
        description="List every planting whose days between watering have passed since it was last "
            "watered, or planted.",
    );

    commands.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List every planting whose days to harvest have passed since it was planted.",
    );

    p = commands.add_parser(
        "fits",
        help="what can go in a bed",
        description="Say how much room a bed has left, and which plants help, do not affect, or "
            "harm what is already there.",
    );
    p.add_argument("bed", help="the bed");

    p = commands.add_parser(
        "affected",
        help="what removing a plant affects",
        description="List every planting the plant helps in the beds it shares, every planting "
            "those help, and so on, each once.",
    );
    p.add_argument("plant", help="a plant, such as 'basil', or a planting's number, such as '#3'");
    p.add_argument("--bed", default="", help="only the plant's plantings in this bed");

    commands.add_parser(
        "chat",
        help="talk with the assistant",
        description="Talk about the garden in plain words. The assistant answers as it writes, "
            "remembers the conversation until the chat ends, and changes the garden only when "
            "asked. It needs an OpenAI key in OPENAI_API_KEY. Say 'bye' or press Ctrl-D to stop.",
    );

    return parser;
}

impl today_from_env -> date {
    given = os.environ.get("PLOTKEEPER_TODAY", "");
    if given {
        return parse_day(given);
    }
    return date.today();
}

impl dispatch(keeper: Keeper, args: any) -> str {
    command: str = args.command;
    match command {
        case "beds":
            return keeper.list_beds();
        case "add-bed":
            return keeper.add_bed(str(args.name), int(args.size));
        case "remove-bed":
            return keeper.remove_bed(str(args.name));
        case "plants":
            return keeper.list_plants();
        case "add-plant":
            return keeper.add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
        case "pairs":
            return keeper.list_pairs(str(args.plant));
        case "add-pair":
            return keeper.add_pair(str(args.first), str(args.second), str(args.relation));
        case "plantings":
            return keeper.list_plantings(str(args.bed));
        case "plant":
            return keeper.plant(
                str(args.plant), str(args.bed), int(args.count), str(args.date), bool(args.force)
            );
        case "remove":
            return keeper.remove_planting(int(args.id));
        case "watered":
            return keeper.record_watering(
                [int(i) for i in args.ids], str(args.bed), bool(args.all_due)
            );
        case "water":
            return keeper.needs_water();
        case "harvest":
            return keeper.ready_to_harvest();
        case "fits":
            return keeper.what_fits(str(args.bed));
        case "affected":
            return keeper.affected(str(args.plant), str(args.bed));
        case _:
            raise Refused(f"'{command}' is not a command.");
    }
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code is None else int(e.code);
    }
    if args.command is None {
        parser.print_help(sys.stderr);
        return 2;
    }
    try {
        if args.command == "chat" {
            return chat(GARDEN_FILE, today_from_env());
        }
        keeper = open_keeper(GARDEN_FILE, today_from_env());
        print(dispatch(keeper, args));
    } except UnknownName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except Clash as e {
        print(f"plotkeeper: {e} Give --force to plant it there anyway.", file=sys.stderr);
        return 3;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 3;
    }
    return 0;
}
