impl count_arg(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}' must be at least 1");
    }
    return n;
}

impl day_arg(text: str) -> str {
    if text == "" {
        return "";
    }
    try {
        return date.fromisoformat(text).isoformat();
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2026-05-01");
    }
}

impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Keep track of a vegetable garden: its beds, what is planted where and when, "
            "which plants help or harm each other, and when each planting needs water. The garden "
            "is kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name or a refused change, 2 for a "
            "wrong command line. `plotkeeper COMMAND --help` explains a command.",
    );
    p.add_argument(
        "--today",
        type=day_arg,
        default="",
        metavar="DATE",
        help="act as if today were DATE (YYYY-MM-DD)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;

    sub.add_parser(
        "beds",
        help="list the beds and what each holds",
        description="List the beds, the room each has and what is planted in it.",
    );

    c = sub.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    c.add_argument("name", help="the bed's name, such as 'bed 2'");
    c.add_argument("room", type=count_arg, help="how many plants it has room for");

    c = sub.add_parser(
        "remove-bed",
        help="remove a bed and what is planted in it",
        description="Remove a bed, and every planting in it.",
    );
    c.add_argument("name", help="the bed's name");

    sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with the days between watering and the days to harvest.",
    );

    c = sub.add_parser(
        "add-plant", help="add a plant", description="Add a kind of plant the garden can grow."
    );
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument(
        "water_every", type=count_arg, metavar="WATER_DAYS", help="days between waterings"
    );
    c.add_argument(
        "harvest_after",
        type=count_arg,
        metavar="HARVEST_DAYS",
        help="days from planting to harvest",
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
        description="Add a pair: FIRST helps SECOND, or FIRST harms SECOND, when they share a bed.",
    );
    c.add_argument("first", help="a plant");
    c.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", help="another plant");

    c = sub.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant COUNT of a plant in a bed. A plant that harms one already in the bed is "
            "refused unless --force is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=count_arg, nargs="?", default=1, help="how many (default 1)");
    c.add_argument(
        "--on",
        type=day_arg,
        default="",
        metavar="DATE",
        help="the day it was planted (default today)",
    );
    c.add_argument("--force", action="store_true", help="plant it even next to a plant it harms");

    c = sub.add_parser(
        "plantings",
        help="list the plantings, with their numbers",
        description="List every planting with its number, or only those in one bed.",
    );
    c.add_argument("bed", nargs="?", default="", help="only this bed");

    c = sub.add_parser(
        "unplant",
        help="remove a planting",
        description="Remove a planting by its number (see `plotkeeper plantings`).",
    );
    c.add_argument("number", type=count_arg, help="the planting's number");

    c = sub.add_parser(
        "watered",
        help="record that plantings were watered",
        description="Record that plantings were watered: by number, every planting in a bed, or "
            "all.",
    );
    c.add_argument(
        "numbers", type=count_arg, nargs="*", metavar="NUMBER", help="the plantings' numbers"
    );
    c.add_argument("--bed", default="", help="every planting in this bed");
    c.add_argument("--all", action="store_true", help="every planting");
    c.add_argument(
        "--on",
        type=day_arg,
        default="",
        metavar="DATE",
        help="the day they were watered (default today)",
    );
    sub.add_parser(
        "chat",
        help="talk with the assistant",
        description="Talk with the assistant in plain words, such as 'put three tomatoes in bed "
            "2', 'what can go next to the basil?' or 'what needs water today?'. It reads and "
            "changes the garden only as you ask, asks before planting next to a plant it harms, "
            "and remembers the conversation until it ends ('bye' or Ctrl-D). Needs OPENAI_API_KEY "
            "in the environment.",
    );
    sub.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those whose days between watering "
            "have passed since they were last watered.",
    );
    sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed since they were planted.",
    );
    c = sub.add_parser(
        "fits",
        help="what can go in a bed",
        description="Say what can go in a bed, given what is already there: plants that help or "
            "are helped by its plants, plants that are fine, and plants to keep out.",
    );
    c.add_argument("bed", help="the bed's name");
    c = sub.add_parser(
        "affected",
        help="what removing a plant affects",
        description="Say which plantings are affected if a plant (or one planting, by its number) "
            "is removed: every planting it helps in the same bed, every planting those help, and "
            "so on, each listed once.",
    );
    c.add_argument("name", help="a plant's name, or a planting's number");
    c.add_argument("--bed", default="", help="only the plant's plantings in this bed");
    return p;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    args = parser.parse_args(argv);
    command: str = args.command;
    set_today(str(args.today));
    load();
    changed = False;
    if command == "beds" {
        print(show_beds());
    } elif command == "add-bed" {
        b = add_bed(str(args.name), int(args.room));
        print(f"Added {b.name}, with room for {b.room}.");
        changed = True;
    } elif command == "remove-bed" {
        print(f"Removed {remove_bed(str(args.name))}.");
        changed = True;
    } elif command == "plants" {
        print(show_plants());
    } elif command == "add-plant" {
        kind = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
        print(
            f"Added {kind.name}: water every {kind.water_every} day(s), ready after "
            f"{kind.harvest_after} days.",
        );
        changed = True;
    } elif command == "pairs" {
        print(show_pairs(str(args.plant)));
    } elif command == "add-pair" {
        print(f"Noted: {add_pair(str(args.first), str(args.relation), str(args.second))}.");
        changed = True;
    } elif command == "plant" {
        put = put_in(
            str(args.bed), str(args.plant), int(args.count), str(args.on), bool(args.force)
        );
        print(f"Planted {planting_line(put)}.");
        changed = True;
    } elif command == "plantings" {
        print(show_plantings(str(args.bed)));
    } elif command == "unplant" {
        print(f"Removed {take_out(int(args.number))}.");
        changed = True;
    } elif command == "watered" {
        nums: list[int] = [int(n) for n in args.numbers];
        if bool(args.all) {
            nums.extend([pl.num for pl in plantings()]);
        }
        if str(args.bed) {
            nums.extend([pl.num for pl in plantings_in(find_bed(str(args.bed)))]);
        }
        if not nums {
            parser.error("watered: give planting numbers, --bed BED or --all");
        }
        for n in sorted(set(nums)) {
            pl = water(n, str(args.on));
            print(f"Watered {planting_line(pl)}.");
        }
        changed = True;
    } elif command == "chat" {
        return chat_loop();
    } elif command == "water" {
        print(show_water(today()));
    } elif command == "harvest" {
        print(show_harvest(today()));
    } elif command == "fits" {
        print(show_advice(str(args.bed)));
    } elif command == "affected" {
        print(show_affected(str(args.name), str(args.bed)));
    }
    if changed {
        save();
    }
    return 0;
}

impl main(argv: list[str]) -> int {
    try {
        return run(argv);
    } except UnknownName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    }
}
