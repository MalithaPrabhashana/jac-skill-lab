impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and when each planting needs water. "
            "The garden is kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when the command worked, 1 when a name is wrong or the garden "
            "refuses the change, 2 when the command line is wrong. Run 'plotkeeper COMMAND --help' "
            "for one command's help.",
    );
    p.add_argument(
        "--today", metavar="YYYY-MM-DD", help="treat this date as today (default: the real date)"
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    cmds.required = True;

    cmds.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List every bed, how much of its room is used, and its plantings.",
    );

    c = cmds.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    c.add_argument("name", help="the bed's name, such as 'bed 2' (quote names with spaces)");
    c.add_argument("room", type=int, help="how many plants fit in it");

    c = cmds.add_parser(
        "remove-bed",
        help="remove a bed and everything planted in it",
        description="Remove a bed and every planting in it.",
    );
    c.add_argument("name", help="the bed's name");

    c = cmds.add_parser(
        "resize-bed",
        help="change how many plants a bed has room for",
        description="Change how many plants a bed has room for.",
    );
    c.add_argument("name", help="the bed's name");
    c.add_argument("room", type=int, help="its new room");

    cmds.add_parser(
        "plants",
        help="list the plants Plotkeeper knows",
        description="List every plant with its days between watering and days to harvest.",
    );

    c = cmds.add_parser(
        "add-plant",
        help="teach Plotkeeper a new plant",
        description="Add a plant with its days between watering and its days to harvest.",
    );
    c.add_argument("name", help="the plant's name, singular, such as 'kale'");
    c.add_argument(
        "--water", type=int, required=True, metavar="DAYS", help="days between waterings"
    );
    c.add_argument(
        "--harvest", type=int, required=True, metavar="DAYS", help="days from planting to harvest"
    );

    c = cmds.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List which plants help or harm each other when they share a bed; with a "
            "plant, only its own pairs.",
    );
    c.add_argument("plant", nargs="?", default="", help="show only this plant's pairs");

    c = cmds.add_parser(
        "add-pair",
        help="record that one plant helps or harms another",
        description="Record that plant A helps or harms plant B when they share a bed, as in: "
            "plotkeeper add-pair basil helps tomato.",
    );
    c.add_argument("first", metavar="A", help="the plant that helps or harms");
    c.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", metavar="B", help="the plant it helps or harms");

    c = cmds.add_parser(
        "plant",
        help="put a plant in a bed",
        description="Put a number of one plant in a bed. Plotkeeper refuses when the bed is full, "
            "or when the plant harms, or is harmed by, something already in the bed, unless "
            "--anyway is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=1, help="how many (default 1)");
    c.add_argument("--on", metavar="YYYY-MM-DD", help="the date it was planted (default today)");
    c.add_argument(
        "--anyway", action="store_true", help="plant even next to a plant it harms or that harms it"
    );

    c = cmds.add_parser(
        "unplant",
        help="take a plant out of a bed",
        description="Take every planting of one plant out of a bed.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");

    cmds.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today, or are overdue.",
    );

    c = cmds.add_parser(
        "watered",
        help="record that a bed was watered",
        description="Record that a bed, or one plant in it, was watered today (or on --on).",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    c.add_argument("--on", metavar="YYYY-MM-DD", help="the date it was watered (default today)");

    cmds.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings that are ready to harvest.",
    );

    c = cmds.add_parser(
        "suggest",
        help="what can go in a bed",
        description="Say what can go in a bed, given what is already there: plants that harm "
            "nothing there and that nothing there harms, best companions first.",
    );
    c.add_argument("bed", help="the bed's name");

    c = cmds.add_parser(
        "affected",
        help="what is affected if a plant is removed",
        description="Say which plantings would lose help if a plant were removed: every planting "
            "it helps in the same bed, every planting those help, and so on.",
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument("--bed", default="", help="only remove it from this bed");

    cmds.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It needs OPENAI_API_KEY. End the "
            "chat with 'quit', 'exit' or Ctrl-D.",
    );
    return p;
}

impl parse_day(text: any, today: date) -> date {
    if text is None {
        return today;
    }
    try {
        return date.fromisoformat(str(text));
    } except ValueError {
        raise BadDate(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl run(argv: list[str], path: str) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code is None else int(e.code);
    }
    try {
        today = parse_day(args.today, date.today());
        on = parse_day(getattr(args, "on", None), today);
    } except BadDate as e {
        parser.print_usage(sys.stderr);
        print(f"plotkeeper: error: {e}", file=sys.stderr);
        return 2;
    }
    try {
        open_garden(path);
        command: str = args.command;
        changed = True;
        if command == "beds" {
            print(describe_beds());
            changed = False;
        } elif command == "add-bed" {
            bed = add_bed(args.name, args.room);
            print(f"Added {bed.name}, with room for {bed.room}.");
        } elif command == "remove-bed" {
            gone = remove_bed(args.name);
            print(f"Removed {args.name} and {plural(gone, 'planting')} in it.");
        } elif command == "resize-bed" {
            bed = resize_bed(args.name, args.room);
            print(f"{bed.name} now has room for {bed.room}.");
        } elif command == "plants" {
            print(describe_plants());
            changed = False;
        } elif command == "add-plant" {
            plant = add_plant(args.name, args.water, args.harvest);
            print(
                f"Added {plant.name}: water every {plant.water_days} days, harvest after "
                f"{plant.harvest_days} days.",
            );
        } elif command == "pairs" {
            print(describe_pairs(args.plant));
            changed = False;
        } elif command == "add-pair" {
            print(f"Noted: {add_pair(args.first, args.kind == 'helps', args.second)}.");
        } elif command == "plant" {
            planting = plant_in(args.bed, args.plant, args.count, on, args.anyway);
            print(f"Planted {describe_planting(planting)}.");
        } elif command == "unplant" {
            n = unplant(args.bed, args.plant);
            print(f"Took {n} {find_plant(args.plant).name} out of {find_bed(args.bed).name}.");
        } elif command == "watered" {
            n = water(args.bed, args.plant, on);
            print(
                f"Watered {plural(n, 'planting')} in {find_bed(args.bed).name} on {on.isoformat()}."
            );
        } elif command == "water" {
            print(describe_water(today));
            changed = False;
        } elif command == "harvest" {
            print(describe_harvest(today));
            changed = False;
        } elif command == "suggest" {
            print(describe_fits(args.bed));
            changed = False;
        } elif command == "affected" {
            print(describe_affected(args.plant, args.bed));
            changed = False;
        } else {
            return chat(today);
        }
        if changed {
            save_garden();
        }
    } except Clash as e {
        print(
            f"plotkeeper: not planted: {e} (add --anyway to plant it regardless)", file=sys.stderr
        );
        return 1;
    } except GardenError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}
