impl day_arg(text: str) -> str {
    try {
        return parse_day(text).isoformat();
    } except ValueError as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}

impl positive(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}' is not a positive number");
    }
    return n;
}

impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and what needs water. The garden is "
            "kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a name that is not in the garden, 2 for a "
            "wrong command line, 3 when the garden refused a change (no room, a harmful neighbour "
            "without --force, a name taken). `plotkeeper COMMAND --help` explains a command.",
    );
    p.add_argument(
        "--today",
        type=day_arg,
        metavar="DATE",
        help="act as if today were DATE (YYYY-MM-DD); PLOTKEEPER_TODAY does the same",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;
    sub.add_parser(
        "beds",
        help="list the beds and what is in each",
        description="List the beds, how full each is, and what grows there.",
    );
    c = sub.add_parser(
        "add-bed", help="add a bed", description="Add a bed with room for SIZE plants."
    );
    c.add_argument("name", metavar="NAME", help="the bed's name, such as 'bed 2' or 'herbs'");
    c.add_argument("size", metavar="SIZE", type=positive, help="how many plants it has room for");
    c = sub.add_parser(
        "remove-bed", help="remove an empty bed", description="Remove a bed. It must be empty."
    );
    c.add_argument("name", metavar="NAME");
    c = sub.add_parser(
        "resize-bed",
        help="change how many plants a bed has room for",
        description="Change how many plants a bed has room for.",
    );
    c.add_argument("name", metavar="NAME");
    c.add_argument("size", metavar="SIZE", type=positive);
    sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest.",
    );
    c = sub.add_parser(
        "add-plant", help="teach the garden a new plant", description="Add a kind of plant."
    );
    c.add_argument("name", metavar="NAME");
    c.add_argument(
        "--water-every", type=positive, required=True, metavar="DAYS", help="days between waterings"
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
        description="List the known pairs: PLANT helps OTHER, or PLANT harms OTHER, when they "
            "share a bed.",
    );
    c = sub.add_parser(
        "add-pair",
        help="record that one plant helps or harms another",
        description="Record that PLANT helps, or harms, OTHER when they share a bed.",
    );
    c.add_argument("plant", metavar="PLANT");
    c.add_argument("relation", choices=["helps", "harms"], metavar="helps|harms");
    c.add_argument("other", metavar="OTHER");
    sub.add_parser(
        "plantings",
        help="list every planting with its number",
        description="List every planting: its number, plant, bed, count and dates.",
    );
    c = sub.add_parser(
        "plant",
        help="put plants in a bed",
        description="Plant COUNT of PLANT in BED. Refused when the bed has no room, or when the "
            "plant would share the bed with one it harms or that harms it (unless --force).",
    );
    c.add_argument("plant", metavar="PLANT");
    c.add_argument("bed", metavar="BED");
    c.add_argument("-n", "--count", type=positive, default=1, help="how many (default 1)");
    c.add_argument(
        "--on", type=day_arg, metavar="DATE", help="the day it was planted (default today)"
    );
    c.add_argument(
        "--force", action="store_true", help="plant even next to a plant it harms or is harmed by"
    );
    c = sub.add_parser(
        "unplant",
        help="take a planting out",
        description="Take planting ID out of its bed, or only COUNT of its plants.",
    );
    c.add_argument("id", metavar="ID", type=positive);
    c.add_argument("-n", "--count", type=positive, help="take out only this many");
    sub.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those not watered for at least "
            "their plant's days between watering.",
    );
    c = sub.add_parser(
        "watered",
        help="record that plantings were watered",
        description="Record a watering. Name planting IDs, or --bed for a whole bed, or --due for "
            "everything that needs water today.",
    );
    c.add_argument("ids", metavar="ID", type=positive, nargs="*");
    c.add_argument("--bed", metavar="BED", help="every planting in this bed");
    c.add_argument("--due", action="store_true", help="every planting that needs water today");
    c.add_argument(
        "--on", type=day_arg, metavar="DATE", help="the day of the watering (default today)"
    );
    sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings that are ready to harvest: planted at least their plant's "
            "days to harvest ago.",
    );
    c = sub.add_parser(
        "fits",
        help="what can go in a bed",
        description="Say what can go in BED given what is there: plants that help or are helped by "
            "its plants first, then neutral ones; plants that would harm or be harmed are left "
            "out, with why.",
    );
    c.add_argument("bed", metavar="BED");
    c = sub.add_parser(
        "companions",
        help="what helps or harms a plant",
        description="Say which plants PLANT helps, is helped by, harms and is harmed by.",
    );
    c.add_argument("plant", metavar="PLANT");
    c = sub.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="Say what removing PLANT would affect: every planting it helps, every planting "
            "those help, and so on, each once. A planting helps another of a plant it helps in the "
            "same bed.",
    );
    c.add_argument("plant", metavar="PLANT");
    c.add_argument("--bed", metavar="BED", help="remove it from this bed only");
    sub.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It reads and changes the garden "
            "only as you ask. Needs OPENAI_API_KEY. End with 'exit', 'quit' or Ctrl-D.",
    );
    return p;
}

impl run_command(args: any) -> str {
    cmd: str = args.command;
    if cmd == "beds" {
        return bed_lines();
    } elif cmd == "add-bed" {
        b = add_bed(args.name, args.size);
        return f"Added bed '{b.name}' with room for {b.size}.";
    } elif cmd == "remove-bed" {
        return remove_bed(args.name);
    } elif cmd == "resize-bed" {
        b = resize_bed(args.name, args.size);
        return f"Bed '{b.name}' now has room for {b.size}.";
    } elif cmd == "plants" {
        return plant_lines();
    } elif cmd == "add-plant" {
        p = add_plant(args.name, args.water_every, args.harvest_after);
        return f"Added {p.name}: water every {p.water_days} day(s), ready after {p.harvest_days} "
            f"days.";
    } elif cmd == "pairs" {
        return pair_lines();
    } elif cmd == "add-pair" {
        return add_pair(args.plant, args.relation, args.other);
    } elif cmd == "plantings" {
        return planting_lines();
    } elif cmd == "plant" {
        on: str = args.on or "";
        force: bool = args.force;
        planting = plant_in(args.plant, args.bed, args.count, on, force);
        return f"Planted {describe_planting(planting)}.";
    } elif cmd == "unplant" {
        n: int = args.count or 0;
        return unplant(args.id, n);
    } elif cmd == "water" {
        return water_lines();
    } elif cmd == "watered" {
        wday: str = args.on or "";
        ids: list[int] = args.ids;
        bed: str = args.bed or "";
        due: bool = args.due;
        if due {
            if ids {
                raise ValueError("give planting IDs or --due, not both");
            }
            return water_due(bed, wday);
        }
        if ids and bed {
            raise ValueError("give planting IDs or --bed, not both");
        }
        if bed {
            return water_bed(bed, wday);
        }
        if not ids {
            raise ValueError("say what was watered: planting IDs, --bed BED or --due");
        }
        return record_watering(ids, wday);
    } elif cmd == "harvest" {
        return harvest_lines();
    } elif cmd == "fits" {
        return fit_lines(args.bed);
    } elif cmd == "companions" {
        return companion_lines(args.plant);
    } elif cmd == "affected" {
        only: str = args.bed or "";
        return affected_lines(args.plant, only);
    }
    raise ValueError(f"unknown command {cmd}");
}

impl main(argv: list[str]) -> int {
    parser = make_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code = e.code;
        return int(code) if isinstance(code, int) else EXIT_USAGE;
    }
    if args.today {
        use_today(args.today);
    }
    try {
        open_garden(GARDEN_FILE);
        print(run_command(args));
    } except NotFound as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_NAME;
    } except Refused as e {
        print(f"plotkeeper: refused: {e}", file=sys.stderr);
        return EXIT_REFUSED;
    } except ValueError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_USAGE;
    }
    return EXIT_OK;
}
