impl positive(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"{n} is not 1 or more");
    }
    return n;
}

impl command_line -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and when each planting needs water.",
        epilog=EPILOG,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    raw = argparse.RawDescriptionHelpFormatter;

    c = cmds.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List every bed, how full it is, and its plantings.",
        formatter_class=raw,
    );

    c = cmds.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with room for a number of plants.",
        formatter_class=raw,
    );
    c.add_argument("name", help="the bed's name, such as 2 or herbs");
    c.add_argument(
        "--room", type=positive, required=True, help="how many plants the bed has room for"
    );

    c = cmds.add_parser(
        "remove-bed",
        help="remove a bed and everything planted in it",
        description="Remove a bed, with every planting in it.",
        formatter_class=raw,
    );
    c.add_argument("name", help="the bed's name");

    c = cmds.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant, with its days between watering and its days to harvest.",
        formatter_class=raw,
    );

    c = cmds.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant to the ones the garden knows.",
        formatter_class=raw,
    );
    c.add_argument("name", help="the plant's name, such as kale");
    c.add_argument(
        "--water", type=positive, required=True, metavar="DAYS", help="days between watering"
    );
    c.add_argument(
        "--harvest",
        type=positive,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );

    c = cmds.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List which plants help and which harm each other when they share a bed.",
        formatter_class=raw,
    );

    c = cmds.add_parser(
        "relate",
        help="say that one plant helps or harms another",
        description="Say that one plant helps or harms another when they share a bed.\n\n"
            "example: plotkeeper relate basil helps pepper",
        formatter_class=raw,
    );
    c.add_argument("first", help="the plant that helps or harms");
    c.add_argument("how", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", help="the plant it helps or harms");

    c = cmds.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed.\n\n"
            "A plant that would share the bed with one it harms, or one that harms it, is refused "
            "unless --anyway is given.\n\n"
            "example: plotkeeper plant tomato 2 --count 3",
        formatter_class=raw,
    );
    c.add_argument("plant", help="what to plant");
    c.add_argument("bed", help="the bed to plant it in");
    c.add_argument("-n", "--count", type=positive, default=1, help="how many (default 1)");
    c.add_argument(
        "--on",
        default="",
        type=day,
        metavar="DATE",
        help="the day it was planted, YYYY-MM-DD (default today)",
    );
    c.add_argument("--anyway", action="store_true", help="plant it even next to a bad neighbour");

    c = cmds.add_parser(
        "remove",
        help="take a plant out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it, oldest planting first.",
        formatter_class=raw,
    );
    c.add_argument("plant", help="what to take out");
    c.add_argument("bed", help="the bed to take it from");
    c.add_argument("-n", "--count", type=positive, default=0, help="how many (default all)");

    c = cmds.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those watered at least their "
            "plant's days between watering ago.",
        formatter_class=raw,
    );
    c.add_argument(
        "--today",
        default="",
        type=day,
        metavar="DATE",
        help="ask as of this day, YYYY-MM-DD (default today)",
    );

    c = cmds.add_parser(
        "watered",
        help="record that a bed was watered",
        description="Record that a bed, or one plant in it, was watered.",
        formatter_class=raw,
    );
    c.add_argument("bed", help="the bed that was watered");
    c.add_argument(
        "plant", nargs="?", default="", help="only this plant in the bed (default all of it)"
    );
    c.add_argument(
        "--on",
        default="",
        type=day,
        metavar="DATE",
        help="the day it was watered, YYYY-MM-DD (default today)",
    );

    c = cmds.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings that have grown for at least their plant's days to harvest.",
        formatter_class=raw,
    );
    c.add_argument(
        "--today",
        default="",
        type=day,
        metavar="DATE",
        help="ask as of this day, YYYY-MM-DD (default today)",
    );

    c = cmds.add_parser(
        "fits",
        help="what can go in a bed, given what is there",
        description="List what can go in a bed, given what is already there: good neighbours "
            "first, then plants that are fine, then plants to keep out.",
        formatter_class=raw,
    );
    c.add_argument("bed", help="the bed");

    c = cmds.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="List every planting the plant helps, every planting those help, and so on, "
            "each once: what would lose a helper if the plant were removed.",
        formatter_class=raw,
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument(
        "--bed", default="", help="only the plant in this bed (default every bed it is in)"
    );

    c = cmds.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It reads and changes the garden "
            "when asked. Type `quit` or press Ctrl-D to end.\n\n"
            "It needs OPENAI_API_KEY in the environment.",
        formatter_class=raw,
    );
    return p;
}

impl perform(args: any, path: str) -> str {
    cmd: str = args.command;
    if cmd == "beds" {
        return beds_text();
    }
    if cmd == "plants" {
        return plants_text();
    }
    if cmd == "pairs" {
        return pairs_text();
    }
    if cmd == "water" {
        return water_text(str(args.today));
    }
    if cmd == "harvest" {
        return harvest_text(str(args.today));
    }
    if cmd == "fits" {
        return fits_text(str(args.bed));
    }
    if cmd == "affected" {
        return affected_text(str(args.plant), str(args.bed));
    }
    said = "";
    if cmd == "add-bed" {
        bed = add_bed(str(args.name), int(args.room));
        said = f"Added bed {bed.name} with room for {bed.room}.";
    } elif cmd == "remove-bed" {
        name = find_bed(str(args.name)).name;
        gone = remove_bed(str(args.name));
        said = f"Removed bed {name}" + (f" and the {gone} plants in it." if gone else ".");
    } elif cmd == "add-plant" {
        plant = add_plant(str(args.name), int(args.water), int(args.harvest));
        said = f"Added {plant.name}: water every {plant.water_days} days, ready after "
            f"{plant.harvest_days} days.";
    } elif cmd == "relate" {
        said = relate(str(args.first), str(args.how), str(args.second)) + ".";
    } elif cmd == "plant" {
        made = put(
            str(args.plant), str(args.bed), int(args.count), str(args.on), bool(args.anyway)
        );
        bed = bed_of(made);
        said = f"Planted {args.count} {plant_of(made).name} in bed {bed.name} ({free(bed)} places "
            f"left).";
    } elif cmd == "remove" {
        gone = take_out(str(args.plant), str(args.bed), int(args.count));
        said = f"Took {gone} {find_plant(str(args.plant)).name} out of bed "
            f"{find_bed(str(args.bed)).name}.";
    } elif cmd == "watered" {
        done = water(str(args.bed), str(args.plant), str(args.on));
        said = f"Recorded watering for {done} planting"
            + ("" if done == 1 else "s")
            + f" in bed {find_bed(str(args.bed)).name}.";
    }
    save(path);
    return said;
}

impl run_cli(argv: list[str], path: str) -> int {
    try {
        args = command_line().parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else 0;
    }
    try {
        load(path);
        if str(args.command) == "chat" {
            return chat(path);
        }
        print(perform(args, path));
    } except BadName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 3;
    }
    return 0;
}

impl day(text: str) -> str {
    if not text {
        return "";
    }
    try {
        return iso(text);
    } except Refused as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}
