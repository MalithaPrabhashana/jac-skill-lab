impl build_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and what needs water. The garden is "
            "kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (or a change the garden refuses, "
            "such as a full bed), 2 for a wrong command line.\n"
            "Run `plotkeeper COMMAND --help` for one command's help.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    parser.add_argument(
        "--today", metavar="DATE", default="", help="act as if today were DATE (YYYY-MM-DD)"
    );
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--today",
        metavar="DATE",
        default=argparse.SUPPRESS,
        help="act as if today were DATE (YYYY-MM-DD)",
    );
    sub = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");

    sub.add_parser(
        "beds",
        parents=[common],
        help="list the beds and what is in them",
        description="List the beds, how full each is, and what is in it.",
    );
    p = sub.add_parser(
        "add-bed",
        parents=[common],
        help="add a bed",
        description="Add a bed with room for ROOM plants.",
    );
    p.add_argument("name", metavar="NAME", help="the bed's name, such as 'bed 2'");
    p.add_argument("room", metavar="ROOM", type=int, help="how many plants fit in it");
    p = sub.add_parser(
        "remove-bed",
        parents=[common],
        help="remove an empty bed",
        description="Remove a bed. It must be empty.",
    );
    p.add_argument("name", metavar="NAME");

    sub.add_parser(
        "plants",
        parents=[common],
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest.",
    );
    p = sub.add_parser(
        "add-plant",
        parents=[common],
        help="add a plant",
        description="Add a plant the garden can grow.",
    );
    p.add_argument("name", metavar="NAME", help="the plant's name");
    p.add_argument(
        "--water-every", metavar="DAYS", type=int, required=True, help="days between watering"
    );
    p.add_argument(
        "--harvest-after",
        metavar="DAYS",
        type=int,
        required=True,
        help="days from planting to harvest",
    );

    p = sub.add_parser(
        "pairs",
        parents=[common],
        help="list which plants help or harm each other",
        description="List which plants help or harm each other when they share a bed; with PLANT, "
            "only the pairs it is in.",
    );
    p.add_argument(
        "plant", metavar="PLANT", nargs="?", default="", help="only the pairs this plant is in"
    );
    p = sub.add_parser(
        "add-pair",
        parents=[common],
        help="say that one plant helps or harms another",
        description="Say that FIRST helps (or harms) SECOND when they share a bed.",
    );
    p.add_argument("first", metavar="FIRST");
    p.add_argument("kind", metavar="helps|harms", choices=["helps", "harms"]);
    p.add_argument("second", metavar="SECOND");
    p = sub.add_parser(
        "remove-pair",
        parents=[common],
        help="forget that one plant helps or harms another",
        description="Forget that FIRST helps (or harms) SECOND.",
    );
    p.add_argument("first", metavar="FIRST");
    p.add_argument("kind", metavar="helps|harms", choices=["helps", "harms"]);
    p.add_argument("second", metavar="SECOND");

    p = sub.add_parser(
        "plantings",
        parents=[common],
        help="list what is planted",
        description="List every planting, or those in BED, with when it was planted, last watered, "
            "next needs water and is ready.",
    );
    p.add_argument(
        "bed", metavar="BED", nargs="?", default="", help="only the plantings in this bed"
    );
    p = sub.add_parser(
        "plant",
        parents=[common],
        help="plant something in a bed",
        description="Plant COUNT of PLANT in BED. It refuses when the bed has no room, or when "
            "PLANT and a plant already in BED harm each other, unless --anyway is given.",
    );
    p.add_argument("plant", metavar="PLANT", help="the plant, such as tomato");
    p.add_argument(
        "bed", metavar="BED", help="the bed, by its name (a number n also finds 'bed n')"
    );
    p.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    p.add_argument(
        "--on", metavar="DATE", default="", help="the day it was planted (default today)"
    );
    p.add_argument(
        "--anyway", action="store_true", help="plant even next to a plant it harms or is harmed by"
    );
    p = sub.add_parser(
        "remove",
        parents=[common],
        help="take a plant out of a bed",
        description="Take COUNT of PLANT out of BED; all of them when no count is given.",
    );
    p.add_argument("plant", metavar="PLANT", help="the plant, such as tomato");
    p.add_argument(
        "bed", metavar="BED", help="the bed, by its name (a number n also finds 'bed n')"
    );
    p.add_argument("-n", "--count", type=int, default=0, help="how many (default all)");
    p = sub.add_parser(
        "watered",
        parents=[common],
        help="record that a bed was watered",
        description="Record that BED (or only PLANT in it) was watered today, or on --on DATE.",
    );
    p.add_argument(
        "bed", metavar="BED", help="the bed, by its name (a number n also finds 'bed n')"
    );
    p.add_argument(
        "plant", metavar="PLANT", nargs="?", default="", help="only this plant in the bed"
    );
    p.add_argument(
        "--on", metavar="DATE", default="", help="the day it was watered (default today)"
    );
    sub.add_parser(
        "water",
        parents=[common],
        help="what needs water today",
        description="List the plantings that need water today: those whose days between watering "
            "have passed since they were last watered.",
    );
    sub.add_parser(
        "harvest",
        parents=[common],
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed since they were planted.",
    );
    p = sub.add_parser(
        "fits",
        parents=[common],
        help="what can go in a bed",
        description="Say what can go in BED given what is already there: its good companions "
            "first, then what else is fine, then what to keep out.",
    );
    p.add_argument("bed", metavar="BED", help="the bed, by its name");
    p = sub.add_parser(
        "companions",
        parents=[common],
        help="what can go next to a plant",
        description="Say which plants PLANT helps, is helped by, harms and is harmed by.",
    );
    p.add_argument("plant", metavar="PLANT", help="the plant, such as basil");
    p = sub.add_parser(
        "affected",
        parents=[common],
        help="what removing a plant would affect",
        description="If PLANT were removed, which plantings would lose its help: every planting it "
            "helps in the same bed, every planting those help, and so on, each listed once.",
    );
    p.add_argument("plant", metavar="PLANT", help="the plant that would be removed");
    p.add_argument(
        "--bed", metavar="BED", default="", help="only the PLANT in this bed (default every bed)"
    );
    sub.add_parser(
        "chat",
        parents=[common],
        help="talk with the gardening assistant",
        description="Start a conversation with the assistant, which reads and changes the garden "
            "when you ask it to. It remembers the conversation until the chat ends; type 'quit' or "
            "press Ctrl-D to end it. It needs OPENAI_API_KEY in the environment.",
    );
    return parser;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        if e.code is None {
            return 0;
        }
        return int(e.code);
    }
    try {
        return dispatch(parser, args);
    } except SystemExit as e {
        if e.code is None {
            return 0;
        }
        return int(e.code);
    }
}

impl dispatch(parser: argparse.ArgumentParser, args: any) -> int {
    command = str(args.command or "");
    if not command {
        parser.print_help(sys.stderr);
        return 2;
    }
    for when in [str(args.today), str(getattr(args, "on", ""))] {
        if when {
            try {
                day(when);
            } except ValueError {
                parser.error(f"'{when}' is not a date; write it as YYYY-MM-DD");
            }
        }
    }
    if command == "plant" and int(args.count) < 1 {
        parser.error("--count must be at least 1");
    }
    if command == "remove" and int(args.count) < 0 {
        parser.error("--count cannot be negative");
    }
    if command == "add-bed" and int(args.room) < 1 {
        parser.error("ROOM must be at least 1");
    }
    if command == "add-plant" and (int(args.water_every) < 1 or int(args.harvest_after) < 1) {
        parser.error("--water-every and --harvest-after must be at least 1");
    }
    set_today(str(args.today));
    open_garden("plotkeeper.json");
    if command == "chat" {
        return chat();
    }
    try {
        if command == "beds" {
            print(beds_text());
        } elif command == "add-bed" {
            b = add_bed(str(args.name), int(args.room));
            print(f"Added {b.name}, with room for {b.room}.");
        } elif command == "remove-bed" {
            called = find_bed(str(args.name)).name;
            remove_bed(str(args.name));
            print(f"Removed {called}.");
        } elif command == "plants" {
            print(plants_text());
        } elif command == "add-plant" {
            p = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
            print(f"Added {p.name}.");
        } elif command == "pairs" {
            print(pairs_text(str(args.plant)));
        } elif command == "add-pair" {
            print("Noted: " + add_pair(str(args.first), str(args.kind), str(args.second)) + ".");
        } elif command == "remove-pair" {
            print(
                "Forgot: " + remove_pair(str(args.first), str(args.kind), str(args.second)) + "."
            );
        } elif command == "plantings" {
            print(plantings_text(str(args.bed)));
        } elif command == "plant" {
            pl = plant_in(
                str(args.plant), str(args.bed), int(args.count), str(args.on), bool(args.anyway)
            );
            print(f"Planted {int(args.count)} {plant_of(pl).name} in {bed_of(pl).name}.");
        } elif command == "remove" {
            n = remove_from(str(args.bed), str(args.plant), int(args.count));
            print(
                f"Removed {n} {find_plant(str(args.plant)).name} from "
                f"{find_bed(str(args.bed)).name}.",
            );
        } elif command == "watered" {
            n = record_watering(str(args.bed), str(args.plant), str(args.on));
            print(f"Recorded watering of {n} planting(s) in {find_bed(str(args.bed)).name}.");
        } elif command == "water" {
            print(water_text());
        } elif command == "harvest" {
            print(harvest_text());
        } elif command == "fits" {
            print(fits_text(str(args.bed)));
        } elif command == "companions" {
            print(companions_text(str(args.plant)));
        } elif command == "affected" {
            print(affected_text(str(args.plant), str(args.bed)));
        } else {
            parser.error(f"unknown command '{command}'");
        }
    } except UnknownName as e {
        return fail(str(e));
    } except Refused as e {
        return fail(str(e));
    }
    return 0;
}

impl fail(message: str) -> int {
    print(f"plotkeeper: {message}", file=sys.stderr);
    return 1;
}
