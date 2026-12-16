impl parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Keep track of a vegetable garden: its beds, what is planted where, which "
            "plants get on, and what needs water.",
        epilog=EPILOG,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    p.add_argument(
        "--today", metavar="DATE", default="", help="act as if today were DATE (YYYY-MM-DD)"
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND");
    sub.required = True;
    sub.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List the beds, how full each is, and its plantings.",
    );
    c = sub.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    c.add_argument("name", help="the bed's name, such as \"bed 2\"");
    c.add_argument("--room", type=int, required=True, help="how many plants fit in it");
    c = sub.add_parser(
        "remove-bed",
        help="remove a bed and what is planted in it",
        description="Remove a bed, and every planting in it.",
    );
    c.add_argument("name", help="the bed's name");
    sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List each plant with its days between watering and its days to harvest.",
    );
    c = sub.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
    );
    c.add_argument("name", help="the plant's name, such as kale");
    c.add_argument(
        "--water", type=int, required=True, metavar="DAYS", help="days between watering"
    );
    c.add_argument(
        "--harvest", type=int, required=True, metavar="DAYS", help="days from planting to harvest"
    );
    sub.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List which plants help and which harm others when they share a bed.",
    );
    c = sub.add_parser(
        "add-pair",
        help="say that one plant helps or harms another",
        description="Say that one plant helps, or harms, another when they share a bed.",
    );
    c.add_argument("first", help="a plant");
    c.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", help="the other plant");
    c = sub.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant that harms, or is harmed by, "
            "one already in the bed is refused unless --anyway is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=1, help="how many (default 1)");
    c.add_argument(
        "--on",
        metavar="DATE",
        default="",
        help="the date it was planted (YYYY-MM-DD, default today)",
    );
    c.add_argument("--anyway", action="store_true", help="plant it even next to a plant it harms");
    c = sub.add_parser(
        "remove",
        help="take plants out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it, newest first.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("--count", type=int, default=0, help="how many to take out (default all)");
    sub.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today, or are late for it.",
    );
    c = sub.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered today",
        description="Record that a bed was watered today: all of it, or only one plant in it.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings that are ready to harvest.",
    );
    c = sub.add_parser(
        "fits",
        help="what can go in a bed, given what is there",
        description="List what can go in a bed: how much room is left, the plants that do well "
            "with what is there, and those to keep out.",
    );
    c.add_argument("bed", help="the bed's name");
    c = sub.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="List every planting that a plant helps, every planting those help, and so on: "
            "what removing the plant would affect.",
    );
    c.add_argument("plant", help="the plant to remove");
    c.add_argument("--bed", default="", help="only the plant in this bed");
    sub.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It needs OPENAI_API_KEY. End "
            "with 'quit' or Ctrl-D.",
    );
    return p;
}

impl run(argv: list[str], folder: str) -> int {
    p = parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
    try {
        when: str = args.today;
        if when {
            set_today(when);
        }
    } except ValueError {
        print(
            f"plotkeeper: --today wants a date like 2026-05-01, not '{args.today}'", file=sys.stderr
        );
        return 2;
    }
    open_garden(folder);
    try {
        return command(args);
    } except UnknownName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except ValueError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 2;
    }
}

impl command(args: any) -> int {
    name: str = args.command;
    if name == "beds" {
        print(beds_text());
    } elif name == "add-bed" {
        bed = add_bed(args.name, args.room);
        save();
        print(f"Added {bed.name}, with room for {bed.room}.");
    } elif name == "remove-bed" {
        bed_name = find_bed(args.name).name;
        gone = remove_bed(args.name);
        save();
        print(f"Removed {bed_name} and the {gone} plants in it.");
    } elif name == "plants" {
        print(plants_text());
    } elif name == "add-plant" {
        kind = add_plant(args.name, args.water, args.harvest);
        save();
        print(
            f"Added {kind.name}: water every {kind.water_days} days, harvest after "
            f"{kind.harvest_days} days.",
        );
    } elif name == "pairs" {
        print(pairs_text());
    } elif name == "add-pair" {
        add_pair(args.first, args.kind, args.second);
        save();
        print(f"Noted: {find_plant(args.first).name} {args.kind} {find_plant(args.second).name}.");
    } elif name == "plant" {
        p = sow(args.bed, args.plant, args.count, args.on, args.anyway);
        save();
        print(f"Planted {describe(p)} in {bed_of(p).name}.");
    } elif name == "remove" {
        gone = uproot(args.bed, args.plant, args.count);
        save();
        print(f"Took {gone} {find_plant(args.plant).name} out of {find_bed(args.bed).name}.");
    } elif name == "water" {
        print(water_text());
    } elif name == "watered" {
        n = water_bed(args.bed, args.plant);
        save();
        print(f"Watered {n} plantings in {find_bed(args.bed).name}.");
    } elif name == "harvest" {
        print(harvest_text());
    } elif name == "fits" {
        print(fits_text(args.bed));
    } elif name == "affected" {
        print(affected_text(args.plant, args.bed));
    } elif name == "chat" {
        return converse();
    }
    return 0;
}
