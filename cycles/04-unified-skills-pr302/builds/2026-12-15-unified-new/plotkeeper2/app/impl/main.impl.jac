impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description=ABOUT,
        epilog=STATUSES,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    sub = p.add_subparsers(dest="cmd", metavar="COMMAND", title="commands");
    sub.required = True;

    sub.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List every bed, how much of its room is used, and its plantings.",
        epilog=STATUSES,
    );

    c = sub.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
        epilog=STATUSES,
    );
    c.add_argument("name", help="the bed's name, such as 'bed 2' or 'herbs'");
    c.add_argument("room", type=positive, help="how many plants fit in it");

    c = sub.add_parser(
        "remove-bed",
        help="remove an empty bed",
        description="Remove a bed. A bed that still has plants in it is refused.",
        epilog=STATUSES,
    );
    c.add_argument("name", help="the bed's name");

    sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the known plants with their days between watering and days to harvest.",
        epilog=STATUSES,
    );

    c = sub.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
        epilog=STATUSES,
    );
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument(
        "--water-every", type=positive, required=True, metavar="DAYS", help="days between watering"
    );
    c.add_argument(
        "--harvest-after",
        type=positive,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );

    sub.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List every pair: which plant helps or harms which when they share a bed.",
        epilog=STATUSES,
    );

    c = sub.add_parser(
        "relate",
        help="add a pair: A helps B, or A harms B",
        description="Record that one plant helps or harms another when they share a bed, as in "
            "'relate basil helps tomato'.",
        epilog=STATUSES,
    );
    c.add_argument("a", help="the plant that helps or harms");
    c.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("b", help="the plant it helps or harms");

    c = sub.add_parser(
        "plant",
        help="put plants in a bed",
        description="Put a number of one plant in a bed. Planting next to a plant it harms (or "
            "that harms it) is refused unless --yes is given.",
        epilog=STATUSES,
    );
    c.add_argument("plant", help="the plant, such as tomato");
    c.add_argument("bed", help="the bed's name");
    c.add_argument("-n", "--count", type=positive, default=1, help="how many (default 1)");
    c.add_argument(
        "--date",
        type=day_arg,
        default="",
        metavar="YYYY-MM-DD",
        help="when it was planted (default today)",
    );
    c.add_argument("--yes", action="store_true", help="plant it even next to a plant it harms");

    c = sub.add_parser(
        "remove",
        help="take plants out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it.",
        epilog=STATUSES,
    );
    c.add_argument("plant", help="the plant");
    c.add_argument("bed", help="the bed's name");
    c.add_argument("-n", "--count", type=positive, default=0, help="how many (default all)");

    c = sub.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        description="Record that the plantings of a bed, or one plant in it, were watered.",
        epilog=STATUSES,
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every plant in the bed)"
    );
    c.add_argument(
        "--date", type=day_arg, default="", metavar="YYYY-MM-DD", help="when (default today)"
    );

    c = sub.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today (or on --date): those whose days "
            "between watering have passed since they were last watered or planted.",
        epilog=STATUSES,
    );
    c.add_argument(
        "--date",
        type=day_arg,
        default="",
        metavar="YYYY-MM-DD",
        help="the day to ask about (default today)",
    );

    c = sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings ready to harvest today (or on --date), and those ready "
            "within a week.",
        epilog=STATUSES,
    );
    c.add_argument(
        "--date",
        type=day_arg,
        default="",
        metavar="YYYY-MM-DD",
        help="the day to ask about (default today)",
    );

    c = sub.add_parser(
        "fits",
        help="what can go in a bed",
        description="Say what can go in a bed, given what is already there: good companions, "
            "plants with no known effect, and plants to avoid.",
        epilog=STATUSES,
    );
    c.add_argument("bed", help="the bed's name");

    c = sub.add_parser(
        "affected",
        help="what removing a plant affects",
        description="Say which plantings lose help if a plant is removed: every planting it helps "
            "in its bed, every planting those help, and so on, each listed once.",
        epilog=STATUSES,
    );
    c.add_argument("plant", help="the plant to remove");
    c.add_argument("--bed", default="", help="only its planting in this bed (default every bed)");

    sub.add_parser(
        "chat",
        help="talk to the assistant about the garden",
        description="Start a conversation with Plotkeeper's assistant. It reads and changes the "
            "garden through the same actions as the plain commands, only when asked, asks before "
            "planting next to a plant that harms it, and asks when a request is unclear. It "
            "remembers the conversation until the chat ends ('quit', or Ctrl-D). Needs "
            "OPENAI_API_KEY in the environment.",
        epilog=STATUSES,
    );

    return p;
}

impl fail(message: str) -> int {
    print(f"plotkeeper: {message}", file=sys.stderr);
    return 1;
}

impl dispatch(args: any) -> bool {
    cmd = str(args.cmd);
    if cmd == "beds" {
        print(show_beds());
        return False;
    }
    if cmd == "plants" {
        print(show_plants());
        return False;
    }
    if cmd == "pairs" {
        print(show_pairs());
        return False;
    }
    if cmd == "add-bed" {
        bed = add_bed(str(args.name), int(args.room));
        print(f"Added {bed.name}, room for {plural(bed.room, 'plant')}.");
        return True;
    }
    if cmd == "remove-bed" {
        gone = remove_bed(str(args.name));
        print(f"Removed {gone.name}.");
        return True;
    }
    if cmd == "add-plant" {
        p = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
        print(
            f"Added {p.name}: water every {plural(p.water_every, 'day')}, ready after "
            f"{plural(p.harvest_after, 'day')}.",
        );
        return True;
    }
    if cmd == "relate" {
        r = relate(str(args.a), str(args.kind), str(args.b));
        print(f"Noted: {r.a} {r.kind} {r.b}.");
        return True;
    }
    if cmd == "plant" {
        day = str(args.date) or today();
        planting = put(str(args.plant), str(args.bed), int(args.count), day, bool(args.yes));
        print(f"Planted: {describe_planting(planting)}.");
        return True;
    }
    if cmd == "remove" {
        bed = find_bed(str(args.bed));
        plant = find_plant(str(args.plant));
        n = take(str(args.plant), str(args.bed), int(args.count));
        print(f"Removed {n} {plant.name} from {bed.name}.");
        return True;
    }
    if cmd == "watered" {
        day = str(args.date) or today();
        done = water(str(args.bed), str(args.plant), day);
        for w in done {
            print(f"Watered {describe_planting(w)}.");
        }
        return True;
    }
    if cmd == "water" {
        print(show_water(str(args.date) or today()));
        return False;
    }
    if cmd == "harvest" {
        print(show_harvest(str(args.date) or today()));
        return False;
    }
    if cmd == "fits" {
        print(show_fits(str(args.bed)));
        return False;
    }
    if cmd == "affected" {
        print(show_affected(str(args.plant), str(args.bed)));
        return False;
    }
    raise Refused(f"unknown command {cmd}");
}

impl run(argv: list[str], path: str) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
    try {
        load(path);
        if str(args.cmd) == "chat" {
            return chat(path);
        }
        changed = dispatch(args);
        if changed {
            save(path);
        }
    } except NotFound as e {
        return fail(str(e));
    } except Conflict as e {
        return fail(f"{e}; add --yes to plant it anyway");
    } except Refused as e {
        return fail(str(e));
    }
    return 0;
}

impl positive(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"{text} is not at least 1");
    }
    return n;
}

impl day_arg(text: str) -> str {
    if text == "" {
        return "";
    }
    try {
        return check_day(text);
    } except Refused as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}
