impl day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2026-12-15");
    }
}

impl positive(text: str) -> int {
    try {
        n = int(text);
        if n >= 1 {
            return n;
        }
    } except ValueError {}
    raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of at least 1");
}

impl parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps a vegetable garden: its beds, what is planted where and "
            "when, which plants help or harm each other, and when each planting needs water. The "
            "garden is kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
            "refused), 2 for a wrong command line. `plotkeeper COMMAND --help` explains a command.",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    sub.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List the beds, how full each is, and each planting with its dates.",
    );
    s = sub.add_parser(
        "add-bed", help="add a bed", description="Add a bed with room for a number of plants."
    );
    s.add_argument("name", help="the bed's name, such as 'bed 2' or 'herbs'");
    s.add_argument("room", type=positive, help="how many plants fit in it");
    s = sub.add_parser(
        "remove-bed",
        help="remove a bed and everything in it",
        description="Remove a bed and every planting in it.",
    );
    s.add_argument("name", help="the bed's name");
    s = sub.add_parser(
        "resize-bed",
        help="change how many plants a bed has room for",
        description="Change how many plants a bed has room for; never below what it holds.",
    );
    s.add_argument("name", help="the bed's name");
    s.add_argument("room", type=positive, help="how many plants fit in it");
    sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant the garden knows, with its days between watering and its "
            "days to harvest.",
    );
    s = sub.add_parser(
        "add-plant",
        help="teach the garden a new plant",
        description="Add a plant the garden can grow.",
    );
    s.add_argument("name", help="the plant's name, such as 'kale'");
    s.add_argument(
        "--water", type=positive, required=True, metavar="DAYS", help="days between watering"
    );
    s.add_argument(
        "--harvest",
        type=positive,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );
    s = sub.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List which plants help and which harm others when they share a bed; with a "
            "plant, only the pairs it is in.",
    );
    s.add_argument("plant", nargs="?", default="", help="only the pairs this plant is in");
    s = sub.add_parser(
        "add-pair",
        help="record that one plant helps or harms another",
        description="Record that plant A helps, or harms, plant B when they share a bed. It "
            "replaces what was known of A and B before.",
    );
    s.add_argument("a", metavar="A", help="the plant that helps or harms");
    s.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    s.add_argument("b", metavar="B", help="the plant that is helped or harmed");
    s.add_argument(
        "--both", action="store_true", help="it works both ways: B helps or harms A too"
    );
    s = sub.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant that harms, or is harmed by, "
            "something in the bed is refused unless --force is given.",
    );
    s.add_argument("plant", help="what to plant, such as tomato");
    s.add_argument("bed", help="the bed to plant it in");
    s.add_argument("-n", "--count", type=positive, default=1, help="how many (default 1)");
    s.add_argument(
        "--date",
        type=day,
        default=None,
        help="the day it was planted, as YYYY-MM-DD (default today)",
    );
    s.add_argument("--force", action="store_true", help="plant it even next to a plant it harms");
    s = sub.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it, oldest first.",
    );
    s.add_argument("plant", help="what to take out");
    s.add_argument("bed", help="the bed to take it from");
    s.add_argument("-n", "--count", type=positive, default=0, help="how many (default all)");
    s = sub.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        description="Record that a bed was watered, or only one plant in it.",
    );
    s.add_argument("bed", help="the bed that was watered");
    s.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    s.add_argument(
        "--date",
        type=day,
        default=None,
        help="the day it was watered, as YYYY-MM-DD (default today)",
    );
    s = sub.add_parser(
        "water",
        help="what needs water today",
        description="List every planting that needs water today: its days between watering have "
            "passed since it was last watered, or planted.",
    );
    s.add_argument(
        "--date", type=day, default=None, help="ask for another day, as YYYY-MM-DD (default today)"
    );
    s = sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List every planting whose days to harvest have passed.",
    );
    s.add_argument(
        "--date", type=day, default=None, help="ask for another day, as YYYY-MM-DD (default today)"
    );
    s = sub.add_parser(
        "fits",
        help="what can go in a bed, given what is there",
        description="List the plants that can go in a bed: none that harms, or is harmed by, what "
            "is there; those that help or are helped first.",
    );
    s.add_argument("bed", help="the bed to plan");
    s = sub.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="If PLANT were removed, which plantings would lose its help: every planting it "
            "helps in a bed they share, every planting those help, and so on, each once.",
    );
    s.add_argument("plant", help="the plant that would be removed");
    s.add_argument("--bed", default="", help="only remove it from this bed");
    sub.add_parser(
        "chat",
        help="talk with the gardening assistant",
        description="Talk with the assistant in plain words. It reads and changes the garden only "
            "as you ask. It needs OPENAI_API_KEY in the environment. Type 'quit' or press Ctrl-D "
            "to end.",
    );
    return p;
}

impl today_or(given: date | None) -> date {
    return given if given is not None else date.today();
}

impl run(argv: list[str]) -> int {
    args = parser().parse_args(argv);
    cmd: str = args.command;
    if cmd == "chat" {
        return chat_loop();
    }
    load_garden();
    try {
        print(perform(cmd, args));
    } except GardenError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}

impl perform(cmd: str, args: argparse.Namespace) -> str {
    if cmd == "beds" {
        return describe_beds();
    } elif cmd == "plants" {
        return describe_plants();
    } elif cmd == "pairs" {
        return describe_pairs(args.plant);
    } elif cmd == "water" {
        return describe_water(today_or(args.date));
    } elif cmd == "harvest" {
        return describe_harvest(today_or(args.date));
    } elif cmd == "fits" {
        return describe_fits(args.bed);
    } elif cmd == "affected" {
        return describe_affected(args.plant, args.bed);
    }
    said = change(cmd, args);
    save_garden();
    return said;
}

impl change(cmd: str, args: argparse.Namespace) -> str {
    if cmd == "add-bed" {
        b = add_bed(args.name, args.room);
        return f"Added {b.name}, with room for {b.room}.";
    } elif cmd == "remove-bed" {
        named = find_bed(args.name).name;
        gone = remove_bed(args.name);
        return f"Removed {named} and its {gone} planting(s).";
    } elif cmd == "resize-bed" {
        b = resize_bed(args.name, args.room);
        return f"{b.name} now has room for {b.room}.";
    } elif cmd == "add-plant" {
        p = add_plant(args.name, args.water, args.harvest);
        return f"Added {p.name}: water every {p.water_every} days, harvest after {p.harvest_after}.";
    } elif cmd == "add-pair" {
        helpful = args.relation == "helps";
        said = add_pair(args.a, args.b, helpful);
        if args.both {
            said += "; " + add_pair(args.b, args.a, helpful);
        }
        return said + ".";
    } elif cmd == "plant" {
        put = plant(args.plant, args.bed, args.count, today_or(args.date), args.force);
        into = bed_of(put);
        return f"Planted {args.count} x {plant_of(put).name} in {into.name} ({room_left(into)} "
            f"places left).";
    } elif cmd == "unplant" {
        taken = unplant(args.plant, args.bed, args.count);
        return f"Took {taken} x {find_plant(args.plant).name} out of {find_bed(args.bed).name}.";
    } elif cmd == "watered" {
        n = water(args.bed, args.plant, today_or(args.date));
        return f"Recorded watering of {n} planting(s) in {find_bed(args.bed).name}.";
    }
    raise GardenError(f"unknown command {cmd}");
}
