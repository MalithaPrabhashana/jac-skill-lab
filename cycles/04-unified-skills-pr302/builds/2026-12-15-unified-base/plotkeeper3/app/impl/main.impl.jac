impl iso_date(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2026-05-01");
    }
}

impl positive(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}' must be 1 or more");
    }
    return n;
}

impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and what needs water. The garden is "
            "kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
            "refuses), 2 for a wrong command line. Run `plotkeeper COMMAND --help` for one "
            "command.",
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    cmds.required = True;
    c = cmds.add_parser(
        "beds",
        help="list the beds and what is planted in them",
        description="List every bed, how full it is, and its plantings.",
    );
    c = cmds.add_parser("bed", help="show one bed", description="Show one bed and its plantings.");
    c.add_argument("name", help="the bed's name");
    c = cmds.add_parser(
        "add-bed", help="add a bed", description="Add a bed with room for a number of plants."
    );
    c.add_argument("name", help="the bed's name, such as 'bed 2'");
    c.add_argument("size", type=positive, help="how many plants it has room for");
    c = cmds.add_parser(
        "resize-bed",
        help="change how many plants a bed has room for",
        description="Change how many plants a bed has room for.",
    );
    c.add_argument("name", help="the bed's name");
    c.add_argument("size", type=positive, help="how many plants it has room for");
    c = cmds.add_parser(
        "remove-bed",
        help="remove a bed and everything planted in it",
        description="Remove a bed, and every planting in it.",
    );
    c.add_argument("name", help="the bed's name");
    c = cmds.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest.",
    );
    c = cmds.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
    );
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument(
        "water_every", metavar="WATER_DAYS", type=positive, help="days between watering"
    );
    c.add_argument(
        "harvest_after", metavar="HARVEST_DAYS", type=positive, help="days from planting to harvest"
    );
    c = cmds.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List which plants help or harm the plants they share a bed with.",
    );
    c.add_argument("plant", nargs="?", default="", help="only the pairs this plant is in");
    c = cmds.add_parser(
        "add-pair",
        help="say that one plant helps or harms another",
        description="Say that one plant helps or harms another when they share a bed: plotkeeper "
            "add-pair basil helps tomato.",
    );
    c.add_argument("first", metavar="PLANT", help="the plant that helps or harms");
    c.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", metavar="OTHER", help="the plant it helps or harms");
    c = cmds.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant that harms, or is harmed by, "
            "something already in the bed is refused unless --anyway is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", nargs="?", type=positive, default=1, help="how many (default 1)");
    c.add_argument(
        "--on",
        type=iso_date,
        default=None,
        metavar="DATE",
        help="the day it was planted, YYYY-MM-DD (default today)",
    );
    c.add_argument(
        "--anyway",
        action="store_true",
        help="plant it even next to a plant it harms or is harmed by",
    );
    c = cmds.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take a number of one plant out of a bed, the latest planted first; all of "
            "them when no number is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", nargs="?", type=positive, default=0, help="how many (default all)");
    c = cmds.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those whose days between watering "
            "have passed since they were last watered (or planted).",
    );
    c.add_argument(
        "--today",
        type=iso_date,
        default=None,
        metavar="DATE",
        help="the day to ask about, YYYY-MM-DD (default today)",
    );
    c = cmds.add_parser(
        "watered",
        help="record that a bed was watered",
        description="Record that a bed, or one plant in it, was watered.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every planting in the bed)"
    );
    c.add_argument(
        "--on",
        type=iso_date,
        default=None,
        metavar="DATE",
        help="the day it was watered, YYYY-MM-DD (default today)",
    );
    c = cmds.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed.",
    );
    c.add_argument(
        "--today",
        type=iso_date,
        default=None,
        metavar="DATE",
        help="the day to ask about, YYYY-MM-DD (default today)",
    );
    c = cmds.add_parser(
        "fits",
        help="what can go in a bed",
        description="What can go in a bed, given what is already there: plants that neither harm "
            "nor are harmed by its plantings, those that help or are helped first, and the room "
            "left.",
    );
    c.add_argument("bed", help="the bed's name");
    c = cmds.add_parser(
        "affected",
        help="what removing a plant affects",
        description="If a plant were removed, which plantings would lose its help: every planting "
            "it helps in its bed, every planting those help, and so on.",
    );
    c.add_argument("plant", help="the plant to remove");
    c.add_argument("--bed", default="", help="only remove it from this bed");
    c = cmds.add_parser(
        "chat",
        help="talk to the assistant",
        description="Talk to the garden assistant in plain words. It reads and changes the garden "
            "for you, and remembers the conversation until you leave. Type 'quit' or press Ctrl-D "
            "to leave. Needs OPENAI_API_KEY.",
    );
    c.add_argument(
        "--today",
        type=iso_date,
        default=None,
        metavar="DATE",
        help="the day the assistant takes as today, YYYY-MM-DD (default today)",
    );
    return p;
}

impl say(text: str) {
    print(text, flush=True);
}

impl complain(text: str) {
    print(f"plotkeeper: {text}", file=sys.stderr, flush=True);
}

impl run(argv: list[str], folder: str = "") -> int {
    parser = make_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else OK;
    }
    command: str = args.command;
    path = garden_path(folder);
    try {
        load_garden(path);
    } except GardenError as e {
        complain(str(e));
        return WRONG_NAME;
    }
    try {
        return dispatch(command, args, path);
    } except HarmWarning as e {
        complain(
            str(e) + ". Nothing was planted; run it again with --anyway to plant it all the same."
        );
    } except GardenError as e {
        complain(str(e));
    }
    return WRONG_NAME;
}

impl pick_day(given: any) -> date {
    if given is None {
        return date.today();
    }
    day: date = given;
    return day;
}

impl dispatch(command: str, args: any, path: str) -> int {
    if command == "beds" {
        say(show_beds());
    } elif command == "bed" {
        say(show_bed(str(args.name)));
    } elif command == "add-bed" {
        bed = add_bed(str(args.name), int(args.size));
        save_garden(path);
        say(f"Added {bed.name}, with room for {plural(bed.size, 'plant')}.");
    } elif command == "resize-bed" {
        bed = resize_bed(str(args.name), int(args.size));
        save_garden(path);
        say(f"{bed.name} now has room for {plural(bed.size, 'plant')}.");
    } elif command == "remove-bed" {
        name = find_bed(str(args.name)).name;
        gone = remove_bed(name);
        save_garden(path);
        say(f"Removed {name}" + (f" and the {plural(gone, 'plant')} in it." if gone else "."));
    } elif command == "plants" {
        say(show_plants());
    } elif command == "add-plant" {
        kind = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
        save_garden(path);
        say(
            f"Added {kind.name}: water every {plural(kind.water_every, 'day')}, ready "
            f"{plural(kind.harvest_after, 'day')} after planting.",
        );
    } elif command == "pairs" {
        say(show_pairs(str(args.plant)));
    } elif command == "add-pair" {
        pair = add_pair(str(args.first), str(args.relation), str(args.second));
        save_garden(path);
        say(f"Noted: {pair.helper} {pair.relation} {pair.other}.");
    } elif command == "plant" {
        anyway: bool = args.anyway;
        made = sow(str(args.bed), str(args.plant), int(args.count), pick_day(args.on), anyway);
        save_garden(path);
        bed = bed_of(made);
        say(
            f"Planted {plural(int(args.count), plant_of(made).name)} in {bed.name} on "
            f"{made.planted.isoformat()}; room for {room_left(bed)} more.",
        );
    } elif command == "unplant" {
        what = find_plant(str(args.plant)).name;
        bed_name = find_bed(str(args.bed)).name;
        taken = unplant(str(args.bed), str(args.plant), int(args.count));
        save_garden(path);
        say(f"Took {plural(taken, what)} out of {bed_name}.");
    } elif command == "water" {
        say(show_water(pick_day(args.today)));
    } elif command == "watered" {
        day = pick_day(args.on);
        done = mark_watered(str(args.bed), str(args.plant), day);
        save_garden(path);
        bed_name = find_bed(str(args.bed)).name;
        say(
            f"Watered {bed_name} on {day.isoformat()}: "
                + ", ".join([plural(p.count, plant_of(p).name) for p in done])
                + "."
                if done
                else f"{bed_name} has nothing planted to water.",
        );
    } elif command == "harvest" {
        say(show_harvest(pick_day(args.today)));
    } elif command == "fits" {
        say(show_fit(str(args.bed)));
    } elif command == "affected" {
        say(show_affected(str(args.plant), str(args.bed)));
    } elif command == "chat" {
        return chat(path, pick_day(args.today));
    }
    return OK;
}
