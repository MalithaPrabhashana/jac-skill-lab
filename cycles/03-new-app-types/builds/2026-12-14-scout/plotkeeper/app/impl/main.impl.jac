impl parser -> any {
    top = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Keep track of a vegetable garden: its beds, what is planted where and when, "
            + "which plants help or harm each other, and what needs water.",
        epilog="The garden is kept in plotkeeper.json in the current folder. "
            + "Exit status: 0 it worked, 1 a wrong name, 2 a wrong command line, "
            + "3 the garden refused the change (no room, a clash without --yes). "
            + "Run `plotkeeper COMMAND --help` for each command.",
    );
    top.add_argument(
        "--today",
        metavar="YYYY-MM-DD",
        help="act as if today were this date (default: the real date)",
    );
    sub = top.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;

    sub.add_parser(
        "beds",
        help="list the beds and what is in them",
        description="List the beds and what is in each.",
    );

    bed = sub.add_parser("bed", help="add or remove a bed", description="Add or remove a bed.");
    bed_sub = bed.add_subparsers(dest="action", metavar="ACTION");
    bed_sub.required = True;
    bed_add = bed_sub.add_parser(
        "add", help="add a bed", description="Add a bed with room for CAPACITY plants."
    );
    bed_add.add_argument("name", help="the bed's name, such as 'bed 2'");
    bed_add.add_argument("capacity", type=int, help="how many plants it has room for");
    bed_rm = bed_sub.add_parser(
        "remove",
        help="remove an empty bed",
        description="Remove a bed that has nothing planted in it.",
    );
    bed_rm.add_argument("name", help="the bed's name");

    plants = sub.add_parser(
        "plants",
        help="list the kinds of plant, or add one",
        description="List the kinds of plant the garden knows, or add one with `plants add`.",
    );
    plants_sub = plants.add_subparsers(dest="action", metavar="ACTION");
    plants_add = plants_sub.add_parser(
        "add", help="add a kind of plant", description="Add a kind of plant."
    );
    plants_add.add_argument("name", help="the plant's name");
    plants_add.add_argument(
        "--water-every", type=int, required=True, metavar="DAYS", help="days between watering"
    );
    plants_add.add_argument(
        "--harvest-after",
        type=int,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );

    pairs = sub.add_parser(
        "pairs",
        help="list which plants help or harm others, or add a pair",
        description="List which plants help or harm which, or add a pair with `pairs add`.",
    );
    pairs_sub = pairs.add_subparsers(dest="action", metavar="ACTION");
    pairs_add = pairs_sub.add_parser(
        "add",
        help="record that one plant helps or harms another",
        description="Record that PLANT helps (or harms) OTHER when they share a bed.",
    );
    pairs_add.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    pairs_add.add_argument("plant", help="the plant that helps or harms");
    pairs_add.add_argument("other", help="the plant it helps or harms");

    sub.add_parser(
        "plantings",
        help="list every planting",
        description="List every planting: bed, plant, how many, when planted and last watered.",
    );

    pl = sub.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant COUNT of PLANT in BED today (or --date). Refused if the bed has no "
            "room, or, without --yes, if PLANT shares the bed with a plant it harms or is harmed "
            "by.",
    );
    pl.add_argument("plant", help="the kind of plant");
    pl.add_argument("bed", help="the bed");
    pl.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    pl.add_argument("--date", metavar="YYYY-MM-DD", help="the date it was planted (default today)");
    pl.add_argument(
        "-y",
        "--yes",
        action="store_true",
        help="plant even next to a plant it does not get on with",
    );

    un = sub.add_parser(
        "unplant",
        help="take a plant out of a bed",
        description="Take PLANT out of BED: all of it, or --count of it, oldest first.",
    );
    un.add_argument("plant", help="the kind of plant");
    un.add_argument("bed", help="the bed");
    un.add_argument("-n", "--count", type=int, default=0, help="how many (default all)");

    sub.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today (or --today).",
    );

    wd = sub.add_parser(
        "watered",
        help="record that a bed was watered",
        description="Record that BED, or only PLANT in it, was watered today (or --date).",
    );
    wd.add_argument("bed", help="the bed");
    wd.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    wd.add_argument("--date", metavar="YYYY-MM-DD", help="the date it was watered (default today)");

    sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings ready to harvest today (or --today).",
    );

    ft = sub.add_parser(
        "fits",
        help="what can go in a bed",
        description="List the plants that can go in BED, given what is already there, best "
            "companions first.",
    );
    ft.add_argument("bed", help="the bed");

    cp = sub.add_parser(
        "companions",
        help="what a plant helps and harms",
        description="List what PLANT helps, is helped by, harms and is harmed by.",
    );
    cp.add_argument("plant", help="the kind of plant");

    af = sub.add_parser(
        "affected",
        help="what removing a plant affects",
        description="List every planting PLANT helps, every planting those help, and so on, each "
            "once.",
    );
    af.add_argument("plant", help="the kind of plant");

    sub.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It needs OPENAI_API_KEY. Type "
            "'quit' or press Ctrl-D to end.",
    );
    return top;
}

impl run(argv: list[str]) -> int {
    try {
        args = parser().parse_args(argv);
    } except SystemExit as e {
        code = e.code;
        return code if isinstance(code, int) else EXIT_USAGE;
    }
    try {
        today = date.today().isoformat();
        if args.today is not None {
            today = check_day(str(args.today));
        }
        return dispatch(args, today);
    } except UnknownName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_NAME;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_REFUSED;
    }
}

impl day_or(given: any, today: str) -> str {
    return today if given is None else check_day(str(given));
}

impl dispatch(args: any, today: str) -> int {
    cmd = str(args.command);
    load(GARDEN_FILE);
    if cmd == "beds" {
        print(show_beds());
    } elif cmd == "bed" {
        if str(args.action) == "add" {
            b = add_bed(str(args.name), int(args.capacity));
            save(GARDEN_FILE);
            print(f"Added {b.name}, with room for {plural(b.capacity, 'plant')}.");
        } else {
            n = remove_bed(str(args.name));
            save(GARDEN_FILE);
            print(f"Removed {n}.");
        }
    } elif cmd == "plants" {
        if args.action is None {
            print(show_plants());
        } else {
            p = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
            save(GARDEN_FILE);
            print(f"Added {p.name}.");
        }
    } elif cmd == "pairs" {
        if args.action is None {
            print(show_pairs());
        } else {
            said = add_pair(str(args.kind), str(args.plant), str(args.other));
            save(GARDEN_FILE);
            print(f"Recorded: {said}.");
        }
    } elif cmd == "plantings" {
        print(show_plantings());
    } elif cmd == "plant" {
        try {
            made = sow(
                str(args.plant),
                str(args.bed),
                int(args.count),
                day_or(args.date, today),
                bool(args.yes),
            );
        } except Clash as e {
            print(f"plotkeeper: {e}", file=sys.stderr);
            print("Nothing was planted. Run again with --yes to plant it anyway.", file=sys.stderr);
            return EXIT_REFUSED;
        }
        save(GARDEN_FILE);
        b = bed_of(made);
        print(
            f"Planted {int(args.count)} {plant_of(made).name} in {b.name} on {made.planted} "
                + f"({used(b)}/{b.capacity} used).",
        );
    } elif cmd == "unplant" {
        taken = unplant(str(args.plant), str(args.bed), int(args.count));
        save(GARDEN_FILE);
        print(
            f"Took out {taken} {find_plant(str(args.plant)).name} from "
            f"{find_bed(str(args.bed)).name}.",
        );
    } elif cmd == "water" {
        print(show_water(today));
    } elif cmd == "watered" {
        when = day_or(args.date, today);
        count = water(str(args.bed), str(args.plant), when);
        save(GARDEN_FILE);
        print(
            f"Recorded watering of {plural(count, 'planting')} in {find_bed(str(args.bed)).name} "
            f"on {when}.",
        );
    } elif cmd == "harvest" {
        print(show_harvest(today));
    } elif cmd == "fits" {
        print(show_fits(str(args.bed)));
    } elif cmd == "companions" {
        print(show_companions(str(args.plant)));
    } elif cmd == "affected" {
        print(show_affected(str(args.plant)));
    } elif cmd == "chat" {
        return chat(GARDEN_FILE, today);
    }
    return EXIT_OK;
}
