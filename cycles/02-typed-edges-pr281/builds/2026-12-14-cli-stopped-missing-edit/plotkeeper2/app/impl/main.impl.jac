impl day_arg(text: str) -> str {
    if text == "" {
        return "";
    }
    try {
        return check_date(text);
    } except Refused {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl count_arg(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}' is not 1 or more");
    }
    return n;
}

impl build_parser -> argparse.ArgumentParser {
    top = argparse.ArgumentParser(
        prog="plotkeeper",
        description=("Plotkeeper keeps track of a vegetable garden: its beds, what is planted "
            "where and when, which plants help or harm each other, and when each planting needs "
            "water. The garden is kept in plotkeeper.json in the current folder."),
        epilog=("Exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
            "refuses), 2 for a wrong command line. `plotkeeper COMMAND --help` explains a "
            "command."),
    );
    subs = top.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    subs.required = True;
    p = subs.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List the beds, the room each has and what is planted in it.",
    );
    p = subs.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    p.add_argument("name", help="the bed's name, such as 'bed 1' (quote a name with spaces)");
    p.add_argument("size", type=count_arg, help="how many plants it has room for");
    p = subs.add_parser(
        "remove-bed",
        help="remove an empty bed",
        description="Remove a bed that has nothing planted in it.",
    );
    p.add_argument("name", help="the bed's name; a number N also finds 'bed N'");
    p = subs.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest, and "
            "whom they help or harm.",
    );
    p = subs.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
    );
    p.add_argument("name", help="the plant's name, such as tomato");
    p.add_argument(
        "--water", type=count_arg, required=True, metavar="DAYS", help="days between waterings"
    );
    p.add_argument(
        "--harvest",
        type=count_arg,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );
    p = subs.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List the companion pairs: which plants help and which harm each other when "
            "they share a bed.",
    );
    p.add_argument("plant", nargs="?", default="", help="only the pairs this plant is in");
    p = subs.add_parser(
        "pair",
        help="add a companion pair",
        description="Say that one plant helps, or harms, another when they share a bed.",
    );
    p.add_argument("first", help="the plant that helps or harms");
    p.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    p.add_argument("second", help="the plant it helps or harms");
    p = subs.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant that harms, or is harmed by, "
            "one already in the bed is refused unless --anyway is given.",
    );
    p.add_argument("bed", help="the bed; a number N also finds 'bed N'");
    p.add_argument("plant", help="the plant, such as tomato");
    p.add_argument("count", type=count_arg, nargs="?", default=1, help="how many (default 1)");
    p.add_argument(
        "--date",
        type=day_arg,
        default="",
        metavar="YYYY-MM-DD",
        help="the day it was planted (default today)",
    );
    p.add_argument("--anyway", action="store_true", help="plant it even next to a plant it harms");
    p = subs.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take a plant out of a bed: all of it, or a number of it, oldest first.",
    );
    p.add_argument("bed", help="the bed");
    p.add_argument("plant", help="the plant");
    p.add_argument("count", type=count_arg, nargs="?", default=0, help="how many (default all)");
    p = subs.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        description="Record that a bed, or one plant in it, was watered.",
    );
    p.add_argument("bed", help="the bed");
    p.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every planting in the bed)"
    );
    p.add_argument(
        "--date",
        type=day_arg,
        default="",
        metavar="YYYY-MM-DD",
        help="the day it was watered (default today)",
    );
    p = subs.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those whose days between "
            "watering have passed since they were last watered.",
    );
    p.add_argument(
        "--date", type=day_arg, default="", metavar="YYYY-MM-DD", help="ask for this day (default today)"
    );
    p = subs.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed since they were planted.",
    );
    p.add_argument(
        "--date", type=day_arg, default="", metavar="YYYY-MM-DD", help="ask for this day (default today)"
    );
    p = subs.add_parser(
        "fits",
        help="what can go in a bed, given what is already there",
        description="List the plants that can go in a bed: those that harm nothing there and that "
            "nothing there harms, the ones helped by or helping what is there first, with the room "
            "left.",
    );
    p.add_argument("bed", help="the bed");
    p = subs.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="If PLANT were removed, which plantings would be affected: every planting it "
            "helps in the bed it shares, every planting those help, and so on however far it goes, "
            "each listed once.",
    );
    p.add_argument("plant", help="the plant that would be removed");
    p.add_argument("--bed", default="", help="only the plant's planting in this bed (default every bed)");
    p = subs.add_parser(
        "chat",
        help="talk to the gardening assistant",
        description="Start a conversation with the assistant, which reads and changes the garden "
            "when asked. It needs OPENAI_API_KEY in the environment. Type 'bye' or press Ctrl-D "
            "to end it.",
    );
    return top;
}

impl say(lines: list[str], empty: str) {
    if lines {
        for line in lines {
            print(line);
        }
    } else {
        print(empty);
    }
}

impl dispatch(args: argparse.Namespace) -> bool {
    command: str = args.command;
    if command == "beds" {
        say(
            [describe_bed(b) for b in all_beds()],
            "No beds yet: add one with `plotkeeper add-bed NAME SIZE`.",
        );
        return False;
    }
    if command == "add-bed" {
        b = add_bed(str(args.name), int(args.size));
        print(f"Added {b.name}, with room for {b.size}.");
        return True;
    }
    if command == "remove-bed" {
        print(f"Removed {remove_bed(str(args.name))}.");
        return True;
    }
    if command == "plants" {
        say([describe_plant(p) for p in all_plants()], "No plants.");
        return False;
    }
    if command == "add-plant" {
        p = add_plant(str(args.name), int(args.water), int(args.harvest));
        print(f"Added {describe_plant(p)}.");
        return True;
    }
    if command == "pairs" {
        say(describe_pairs(str(args.plant)), "No pairs.");
        return False;
    }
    if command == "pair" {
        print(f"Noted: {add_pair(str(args.first), str(args.relation), str(args.second))}.");
        return True;
    }
    if command == "plant" {
        anyway: bool = args.anyway;
        warned = harm_notes(find_bed(str(args.bed)), find_plant(str(args.plant))) if anyway else [];
        planting = plant_in(
            str(args.bed), str(args.plant), int(args.count), str(args.date), anyway
        );
        for note in warned {
            print(f"Warning: {note}.");
        }
        print(f"Planted: {describe_planting(planting)}.");
        return True;
    }
    if command == "unplant" {
        taken = unplant(str(args.bed), str(args.plant), int(args.count));
        print(
            f"Took {taken} {find_plant(str(args.plant)).name} out of "
            f"{find_bed(str(args.bed)).name}.",
        );
        return True;
    }
    if command == "watered" {
        done = water(str(args.bed), str(args.plant), str(args.date));
        for w in done {
            print(f"Watered {w.count} {plant_of(w).name} in {bed_of(w).name} on {w.watered}.");
        }
        return True;
    }
    if command == "water" {
        day = str(args.date) or today_iso();
        say([describe_water(p, day) for p in needs_water(day)], f"Nothing needs water on {day}.");
        return False;
    }
    if command == "harvest" {
        day = str(args.date) or today_iso();
        say([describe_harvest(p) for p in ready_to_harvest(day)], f"Nothing is ready to harvest on {day}.");
        return False;
    }
    if command == "fits" {
        say(describe_advice(what_fits(str(args.bed))), "");
        return False;
    }
    if command == "affected" {
        gone = find_plant(str(args.plant)).name;
        say(
            [describe_affect(a) for a in affected_by(str(args.plant), str(args.bed))],
            f"Removing {gone} would affect no other planting.",
        );
        return False;
    }
    if command == "chat" {
        return chat();
    }
    return False;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return EXIT_OK if e.code in [0, None] else EXIT_USAGE;
    }
    load_garden();
    try {
        changed = dispatch(args);
    } except GardenError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_NAME;
    }
    if changed {
        save_garden();
    }
    return EXIT_OK;
}
