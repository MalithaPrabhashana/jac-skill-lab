impl make_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and when each planting needs water. "
            "The garden is kept in plotkeeper.json in the current folder.",
        epilog="exit status:\n"
            "  0  it worked\n"
            "  1  a wrong name (no such bed or plant, or a name already taken)\n"
            "  2  a wrong command line\n"
            "  3  refused (no room, a harmful neighbour without --force, an unreadable garden "
            "file)\n\n"
            "examples:\n"
            "  plotkeeper add-bed \"bed 2\" 6\n"
            "  plotkeeper plant tomato \"bed 2\" -n 3\n"
            "  plotkeeper water\n"
            "  plotkeeper chat",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    parser.add_argument(
        "--today",
        metavar="DATE",
        default="",
        help="act as if today were DATE (YYYY-MM-DD); default: the real date",
    );
    commands = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    commands.required = True;
    one = commands.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List every bed, how much of its room is used, and its plantings.",
    );
    one = commands.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    one.add_argument("name", help="the bed's name, such as \"bed 2\"");
    one.add_argument("room", type=int, help="how many plants fit in it");
    one = commands.add_parser(
        "remove-bed",
        help="remove a bed and everything planted in it",
        description="Remove a bed, with everything planted in it.",
    );
    one.add_argument("name", help="the bed's name");
    one = commands.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant with its days between watering and its days to harvest.",
    );
    one = commands.add_parser(
        "add-plant",
        help="teach the garden a new plant",
        description="Add a plant, with how often it needs water and how long it takes to be ready.",
    );
    one.add_argument("name", help="the plant's name, such as zucchini");
    one.add_argument(
        "--water", type=int, required=True, metavar="DAYS", help="days between watering"
    );
    one.add_argument(
        "--harvest", type=int, required=True, metavar="DAYS", help="days from planting to harvest"
    );
    one = commands.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List the plants that help, and those that harm, a plant sharing their bed.",
    );
    one = commands.add_parser(
        "add-pair",
        help="record that one plant helps or harms another",
        description="Record that the first plant helps, or harms, the second when they share a bed.",
        epilog="example: plotkeeper add-pair nasturtium helps cucumber",
    );
    one.add_argument("first", help="the plant that helps or harms");
    one.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    one.add_argument("second", help="the plant helped or harmed");
    one = commands.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant is not put next to one it "
            "harms, or one that harms it, unless --force is given.",
        epilog="example: plotkeeper plant tomato \"bed 2\" -n 3",
    );
    one.add_argument("plant", help="the plant, such as tomato");
    one.add_argument("bed", help="the bed, such as \"bed 2\"");
    one.add_argument("-n", "--count", type=int, default=1, help="how many to plant (default 1)");
    one.add_argument(
        "--date",
        default="",
        metavar="DATE",
        help="the day it was planted, YYYY-MM-DD (default today)",
    );
    one.add_argument(
        "--force", action="store_true", help="plant even next to a plant it harms or that harms it"
    );
    one = commands.add_parser(
        "remove",
        help="take a plant out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it, newest first.",
    );
    one.add_argument("plant", help="the plant");
    one.add_argument("bed", help="the bed");
    one.add_argument(
        "-n", "--count", type=int, default=0, help="how many to take out (default all)"
    );
    one = commands.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        description="Record that a bed was watered: every planting in it, or only the given "
            "plant's.",
    );
    one.add_argument("bed", help="the bed");
    one.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    one.add_argument(
        "--date",
        default="",
        metavar="DATE",
        help="the day it was watered, YYYY-MM-DD (default today)",
    );
    one = commands.add_parser(
        "water",
        help="what needs water today",
        description="List every planting due for water today or overdue.",
    );
    one = commands.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List every planting that is ready to harvest today.",
    );
    one = commands.add_parser(
        "fits",
        help="what can go in a bed",
        description="List the plants that can go in a bed, given what is already there: good "
            "neighbours first, then plants that are fine, then plants that would harm or be "
            "harmed.",
    );
    one.add_argument("bed", help="the bed");
    one = commands.add_parser(
        "affected",
        help="what is affected if a plant is removed",
        description="List every planting that the plant helps, every planting those help, and so "
            "on, each once.",
        epilog="example: plotkeeper affected basil --bed \"bed 2\"",
    );
    one.add_argument("plant", help="the plant that would be removed");
    one.add_argument(
        "--bed", default="", help="only the plant in this bed (default: in every bed)"
    );
    one = commands.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It reads and changes the garden "
            "when you ask it to. Needs OPENAI_API_KEY. End with 'quit' or Ctrl-D.",
    );
    return parser;
}

impl dispatch(args: any, parser: argparse.ArgumentParser) -> str {
    command: str = args.command;
    if command == "beds" {
        return show_beds();
    } elif command == "add-bed" {
        b = add_bed(args.name, args.room);
        return f"Added {b.name}, with room for {b.room}.";
    } elif command == "remove-bed" {
        gone = remove_bed(args.name);
        return f"Removed the bed and the {gone} plants in it.";
    } elif command == "plants" {
        return show_plants();
    } elif command == "add-plant" {
        p = add_plant(args.name, args.water, args.harvest);
        return f"Added {p.name}: water every {p.water_every} days, ready after {p.harvest_after} "
            f"days.";
    } elif command == "pairs" {
        return show_pairs();
    } elif command == "add-pair" {
        return "Recorded: " + add_pair(args.first, args.relation, args.second) + ".";
    } elif command == "plant" {
        there = plant_in(args.plant, args.bed, args.count, args.date, args.force);
        return f"Planted {there.count} {plant_of(there).name} in {bed_of(there).name}.";
    } elif command == "remove" {
        gone = unplant(args.plant, args.bed, args.count);
        return f"Took out {gone}.";
    } elif command == "water" {
        return show_water();
    } elif command == "harvest" {
        return show_harvest();
    } elif command == "fits" {
        return show_fits(args.bed);
    } elif command == "affected" {
        return show_affected(args.plant, args.bed);
    } elif command == "watered" {
        done = water(args.bed, args.plant, args.date);
        return f"Recorded watering of {done} planting(s).";
    }
    parser.error(f"unknown command {command}");
    return "";
}

impl run(argv: list[str]) -> int {
    parser = make_parser();
    args = parser.parse_args(argv);
    try {
        set_today(args.today);
    } except ValueError as e {
        parser.error(str(e));
    }
    try {
        load(GARDEN_FILE);
        if args.command == "chat" {
            return chat();
        }
        text = dispatch(args, parser);
        if text != "" {
            print(text);
        }
        if args.command in [
            "add-bed",
            "remove-bed",
            "add-plant",
            "add-pair",
            "plant",
            "remove",
            "watered",
        ]
        {
            save(GARDEN_FILE);
        }
    } except WrongName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return BAD_NAME;
    } except Harmful as e {
        print(f"plotkeeper: {e} (use --force to plant anyway)", file=sys.stderr);
        return NOT_DONE;
    } except ValueError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return BAD_LINE;
    } except (Refused, BadFile) as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return NOT_DONE;
    }
    return OK;
}
