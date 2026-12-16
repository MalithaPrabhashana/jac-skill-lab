impl parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and when each planting needs water. "
            "The garden is kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (a bed or plant that is not "
            "there), 2 for a wrong command line or a request the garden refuses (no room left, a "
            "harmful neighbour without --force). Run 'plotkeeper COMMAND --help' for each command.",
    );
    p.add_argument(
        "--today",
        metavar="DATE",
        default="",
        help="the date to take as today, like 2026-05-01 (default: the real date)",
    );
    shared = argparse.ArgumentParser(add_help=False);
    shared.add_argument(
        "--today",
        metavar="DATE",
        default=argparse.SUPPRESS,
        help="the date to take as today, like 2026-05-01 (default: the real date)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;
    sub.add_parser(
        "beds",
        parents=[shared],
        help="list the beds and what is in each",
        description="List the beds, how full each is, and its plantings.",
    );
    b = sub.add_parser(
        "add-bed",
        parents=[shared],
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    b.add_argument("name", help="the bed's name, like 'bed 1' (quote names with spaces)");
    b.add_argument("room", type=int, help="how many plants fit in it");
    rb = sub.add_parser(
        "remove-bed",
        parents=[shared],
        help="remove a bed and everything planted in it",
        description="Remove a bed and everything planted in it.",
    );
    rb.add_argument("name", help="the bed's name");
    sub.add_parser(
        "plants",
        parents=[shared],
        help="list the plants Plotkeeper knows",
        description="List the plants, with their days between watering and days to harvest.",
    );
    ap = sub.add_parser(
        "add-plant",
        parents=[shared],
        help="add a kind of plant",
        description="Add a kind of plant, with its days between watering and days to harvest.",
    );
    ap.add_argument("name", help="the plant's name, like 'kale'");
    ap.add_argument(
        "--water-every", type=int, required=True, metavar="DAYS", help="days between waterings"
    );
    ap.add_argument(
        "--harvest-after",
        type=int,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );
    pr = sub.add_parser(
        "pairs",
        parents=[shared],
        help="list which plants help or harm each other",
        description="List which plants help and which harm each other when they share a bed, for "
            "every plant or for one.",
    );
    pr.add_argument("plant", nargs="?", default="", help="only this plant's pairs");
    ad = sub.add_parser(
        "add-pair",
        parents=[shared],
        help="say that one plant helps or harms another",
        description="Say that one plant helps or harms another when they share a bed. 'helps' goes "
            "one way (basil helps tomato); 'harms' counts both ways.",
    );
    ad.add_argument("plant");
    ad.add_argument("how", choices=["helps", "harms"]);
    ad.add_argument("other");
    pl = sub.add_parser(
        "plant",
        parents=[shared],
        help="put plants in a bed",
        description="Put a number of one plant in a bed. Refused when the bed has no room, or when "
            "the bed holds a plant it harms, unless --force.",
    );
    pl.add_argument("plant", help="the plant, like tomato");
    pl.add_argument("bed", help="the bed, like 'bed 2' or 2");
    pl.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    pl.add_argument("--on", metavar="DATE", default="", help="the date planted (default today)");
    pl.add_argument("--force", action="store_true", help="plant even next to a plant it harms");
    up = sub.add_parser(
        "unplant",
        parents=[shared],
        help="take plants out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it, the latest planted "
            "first.",
    );
    up.add_argument("plant");
    up.add_argument("bed");
    up.add_argument("-n", "--count", type=int, default=None, help="how many (default all)");
    sub.add_parser(
        "water",
        parents=[shared],
        help="list what needs water today",
        description="List the plantings that need water today: those whose days between watering "
            "have passed since they were last watered.",
    );
    wd = sub.add_parser(
        "watered",
        parents=[shared],
        help="record that a bed was watered",
        description="Record that a bed, or one plant in it, was watered.",
    );
    wd.add_argument("bed");
    wd.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every plant in the bed)"
    );
    wd.add_argument("--on", metavar="DATE", default="", help="the date watered (default today)");
    sub.add_parser(
        "harvest",
        parents=[shared],
        help="list what is ready to harvest",
        description="List the plantings whose days to harvest have passed since they were planted.",
    );
    ft = sub.add_parser(
        "fits",
        parents=[shared],
        help="what can go in a bed, given what is there",
        description="List the plants that can go in a bed: none that harms or is harmed by what is "
            "there, those that help or are helped first, and the room left.",
    );
    ft.add_argument("bed");
    af = sub.add_parser(
        "affected",
        parents=[shared],
        help="what is affected if a plant is removed",
        description="If a plant is removed, list every planting it helps, every planting those "
            "help, and so on, each once. Plantings help only plantings in the same bed.",
    );
    af.add_argument("plant");
    af.add_argument("--bed", default="", help="only the plant in this bed");
    sub.add_parser(
        "chat",
        parents=[shared],
        help="talk to the assistant",
        description="Talk to the garden assistant in plain words. It reads and changes the garden "
            "with the same actions as these commands. Needs OPENAI_API_KEY. End with 'quit' or "
            "Ctrl-D.",
    );
    return p;
}

impl run(argv: list[str]) -> int {
    args = parser().parse_args(argv);
    command: str = args.command;
    today_text: str = args.today;
    path = garden_file();
    try {
        today = iso(today_text) if today_text else date.today().isoformat();
        load(path);
        if command == "chat" {
            return chat(path, today);
        }
        print(perform(command, args, today));
        if command in CHANGES {
            save(path);
        }
    } except UnknownName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 2;
    }
    return 0;
}

impl perform(command: str, args: argparse.Namespace, today: str) -> str {
    if command == "beds" {
        return show_beds();
    } elif command == "add-bed" {
        bed = add_bed(str(args.name), int(args.room));
        return f"Added {bed.name}, with room for {bed.room}.";
    } elif command == "remove-bed" {
        return f"Removed {remove_bed(str(args.name))} and what was in it.";
    } elif command == "plants" {
        return show_plants();
    } elif command == "add-plant" {
        p = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
        return f"Added {p.name}: water every {p.water_every} days, harvest after {p.harvest_after} "
            f"days.";
    } elif command == "pairs" {
        return show_pairs(str(args.plant));
    } elif command == "add-pair" {
        return "Noted: " + add_pair(str(args.plant), str(args.how), str(args.other)) + ".";
    } elif command == "plant" {
        on: str = args.on or today;
        made = put(str(args.plant), str(args.bed), int(args.count), on, bool(args.force));
        return f"Planted {int(args.count)} {kind_of(made).name} in {bed_of(made).name} on "
            f"{made.planted}.";
    } elif command == "unplant" {
        many: int | None = None;
        if args.count is not None {
            many = int(args.count);
        }
        n = take_out(str(args.plant), str(args.bed), many);
        return f"Took {n} {find_plant(str(args.plant)).name} out of {find_bed(str(args.bed)).name}.";
    } elif command == "watered" {
        on_day: str = args.on or today;
        n = record_watering(str(args.bed), str(args.plant), on_day);
        return f"Recorded watering of {n} planting(s) in {find_bed(str(args.bed)).name} on "
            f"{iso(on_day)}.";
    } elif command == "water" {
        return show_water(today);
    } elif command == "harvest" {
        return show_harvest(today);
    } elif command == "fits" {
        return show_fits(str(args.bed));
    } elif command == "affected" {
        return show_affected(str(args.plant), str(args.bed));
    }
    raise Refused(f"unknown command {command}");
}
