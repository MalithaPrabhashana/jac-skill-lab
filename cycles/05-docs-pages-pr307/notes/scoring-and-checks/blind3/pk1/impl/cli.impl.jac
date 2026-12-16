impl build_parser -> argparse.ArgumentParser {
    raw = argparse.RawDescriptionHelpFormatter;
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants grow well or badly together, and when each planting needs "
            "water.",
        epilog=EPILOG,
        formatter_class=raw,
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");

    def cmd(name: str, summary: str, more: str = "") -> argparse.ArgumentParser {
        return sub.add_parser(
            name,
            help=summary,
            description=summary + ("\n\n" + more if more else ""),
            epilog=EPILOG,
            formatter_class=raw,
        );
    }

    cmd("beds", "List the beds, how full each is and what grows in it.");
    c = cmd("bed", "Show one bed and each planting in it.");
    c.add_argument("name", help="the bed's name, quoted if it has spaces");
    c = cmd("add-bed", "Add a bed with room for a number of plants.");
    c.add_argument("name", help="the bed's name, quoted if it has spaces");
    c.add_argument("capacity", type=int, help="how many plants it has room for");
    c = cmd("remove-bed", "Remove a bed and everything planted in it.");
    c.add_argument("name", help="the bed's name");
    cmd("plants", "List the plants the garden knows, with their watering and harvest days.");
    c = cmd("add-plant", "Teach the garden a new plant.");
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument("water_every", type=int, metavar="WATER_EVERY", help="days between waterings");
    c.add_argument(
        "days_to_harvest", type=int, metavar="DAYS_TO_HARVEST", help="days from planting to harvest"
    );
    c = cmd(
        "pairs", "Show which plants a plant helps, is helped by, and should be kept apart from."
    );
    c.add_argument("plant", help="the plant's name");
    c = cmd(
        "add-pair",
        "Record that one plant helps or harms another when they share a bed.",
        "Example: plotkeeper add-pair nasturtium helps squash",
    );
    c.add_argument("plant", help="the plant that helps or harms");
    c.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("other", help="the plant it helps or harms");
    c = cmd(
        "plant",
        "Plant some of a plant in a bed.",
        "Example: plotkeeper plant tomato 'bed 2' -n 3\n"
        "A plant that harms, or is harmed by, something in the bed is refused unless --anyway is "
        "given.",
    );
    c.add_argument("plant", help="what to plant");
    c.add_argument("bed", help="the bed to plant it in");
    c.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    c.add_argument(
        "--date",
        default="",
        type=date_arg,
        help="the day it was planted, YYYY-MM-DD (default today)",
    );
    c.add_argument(
        "--anyway",
        action="store_true",
        help="plant it even next to a plant it harms or is harmed by",
    );
    c = cmd("unplant", "Take a plant out of a bed: all of it, or --count of it.");
    c.add_argument("plant", help="what to take out");
    c.add_argument("bed", help="the bed to take it from");
    c.add_argument("-n", "--count", type=int, default=0, help="how many (default all)");
    c = cmd(
        "watered",
        "Record that plantings were watered.",
        "With no bed, every planting in the garden; with a bed, every planting in it; with "
        "--plant, only that plant.",
    );
    c.add_argument("bed", nargs="?", default="", help="the bed that was watered (default all)");
    c.add_argument("--plant", default="", help="only this plant");
    c.add_argument(
        "--date",
        default="",
        type=date_arg,
        help="the day it was watered, YYYY-MM-DD (default today)",
    );
    c = cmd("water", "List the plantings that need water today.");
    c.add_argument(
        "--date", default="", type=date_arg, help="ask about this day instead, YYYY-MM-DD"
    );
    c = cmd("harvest", "List the plantings that are ready to harvest.");
    c.add_argument(
        "--date", default="", type=date_arg, help="ask about this day instead, YYYY-MM-DD"
    );
    c = cmd(
        "fits",
        "Say what can go in a bed, given what is already there.",
        "Good companions come first; plants that harm or are harmed by something in the bed are "
        "listed apart.",
    );
    c.add_argument("bed", help="the bed's name");
    c = cmd(
        "affected",
        "Say what removing a plant would affect.",
        "Every planting the plant helps in its bed, every planting those help, and so on, each "
        "listed once.",
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument("--bed", default="", help="only its planting in this bed (default every bed)");
    cmd(
        "chat",
        "Talk to the assistant about the garden, in plain words.",
        "It reads and changes the garden when you ask, and remembers the conversation until you "
        "type 'quit' or press Ctrl-D.\n"
        "It needs an OpenAI API key in OPENAI_API_KEY.",
    );
    return p;
}

impl fail(message: str) -> int {
    print(f"plotkeeper: {message}", file=sys.stderr);
    return 1;
}

impl dispatch(args: any) -> int {
    command: str = args.command;
    match command {
        case "beds":
            print(show_beds());
        case "bed":
            print(show_bed(args.name));
        case "add-bed":
            b = add_bed(args.name, args.capacity);
            save_garden();
            print(f"Added bed '{b.name}' with room for {plural(b.capacity, 'plant')}.");
        case "remove-bed":
            name = find_bed(args.name).name;
            gone = remove_bed(args.name);
            save_garden();
            print(f"Removed bed '{name}' and {plural(gone, 'planting')} in it.");
        case "plants":
            print(show_plants());
        case "add-plant":
            k = add_plant(args.name, args.water_every, args.days_to_harvest);
            save_garden();
            print(
                f"Added {k.name}: water every {plural(k.water_every, 'day')}, ready after "
                f"{k.days_to_harvest} days.",
            );
        case "pairs":
            print(show_companions(args.plant));
        case "add-pair":
            said = add_pair(args.plant, args.relation, args.other);
            save_garden();
            print(said[0].upper() + said[1:] + ".");
        case "plant":
            b = find_bed(args.bed);
            k = find_plant(args.plant);
            clash = clashes(k, b);
            p = plant_in(args.plant, args.bed, args.count, args.date, args.anyway);
            save_garden();
            print(f"Planted {plural(args.count, k.name)} in {b.name} on {p.planted}.");
            for c in clash {
                print(f"Warning: {c.harmer} harms {c.harmed}, and they now share {b.name}.");
            }
        case "unplant":
            k = find_plant(args.plant);
            b = find_bed(args.bed);
            taken = unplant(args.plant, args.bed, args.count);
            save_garden();
            print(f"Took {plural(taken, k.name)} out of {b.name}.");
        case "watered":
            done = record_watering(args.bed, args.plant, args.date);
            save_garden();
            print(f"Recorded watering for {plural(done, 'planting')}.");
        case "water":
            print(show_water(args.date));
        case "harvest":
            print(show_harvest(args.date));
        case "fits":
            print(show_fits(args.bed));
        case "affected":
            print(show_affected(args.plant, args.bed));
        case "chat":
            return chat();
        case _:
            return fail(f"unknown command '{command}'");
    }
    return 0;
}

impl run(argv: list[str]) -> int {
    p = build_parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code is None else int(e.code);
    }
    if args.command is None {
        p.print_help(file=sys.stderr);
        return 2;
    }
    try {
        open_garden();
        return dispatch(args);
    } except NotFound as e {
        return fail(str(e));
    } except Refused as e {
        return fail(str(e));
    } except (OSError, ValueError, KeyError) as e {
        return fail(f"the garden file could not be read or written: {e}");
    }
}

impl date_arg(text: str) -> str {
    if not text.strip() {
        return "";
    }
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}
