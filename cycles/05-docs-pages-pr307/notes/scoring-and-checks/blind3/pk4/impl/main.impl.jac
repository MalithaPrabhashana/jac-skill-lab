impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Keep track of a vegetable garden: its beds, what is planted where and when, "
            "which plants help or harm each other, and when each planting needs water. The garden "
            "is kept in plotkeeper.json in the current folder.",
        epilog="Run 'plotkeeper COMMAND --help' for a command's options. Exit status: 0 when it "
            "worked, 1 for a wrong name or a change the garden refuses, 2 for a wrong command "
            "line.",
    );
    p.add_argument(
        "--today",
        metavar="DATE",
        type=iso_day,
        default="",
        help="act as if today were DATE (YYYY-MM-DD)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", required=True);

    sub.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List the beds, their room, and what is planted in each.",
    );

    c = sub.add_parser(
        "add-bed", help="add a bed", description="Add a bed with room for a number of plants."
    );
    c.add_argument("name", help="the bed's name, such as 'bed 2'");
    c.add_argument("room", type=int, help="how many plants it has room for");

    c = sub.add_parser(
        "remove-bed",
        help="remove an empty bed",
        description="Remove a bed. It must hold no plantings.",
    );
    c.add_argument("name", help="the bed's name");

    sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest.",
    );

    c = sub.add_parser(
        "add-plant", help="add a plant", description="Add a plant the garden can grow."
    );
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument(
        "--water-every", type=int, required=True, metavar="DAYS", help="days between watering"
    );
    c.add_argument(
        "--harvest-after",
        type=int,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );

    c = sub.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List which plants help or harm each other when they share a bed.",
    );
    c.add_argument("plant", nargs="?", default="", help="only the pairs with this plant");

    c = sub.add_parser(
        "add-pair",
        help="say that one plant helps or harms another",
        description="Say that one plant helps or harms another when they share a bed.",
    );
    c.add_argument("first", help="the plant that helps or harms");
    c.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", help="the plant it helps or harms");

    c = sub.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. Refused when the bed has no room, or "
            "when it holds a plant that harms or is harmed by it, unless --anyway is given.",
    );
    c.add_argument("plant", help="what to plant, such as tomato");
    c.add_argument("bed", help="the bed to plant it in");
    c.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    c.add_argument(
        "--on",
        metavar="DATE",
        type=iso_day,
        default="",
        help="the date it was planted (default today)",
    );
    c.add_argument(
        "--anyway",
        action="store_true",
        help="plant it even next to a plant it harms or that harms it",
    );

    c = sub.add_parser(
        "unplant",
        help="take a plant out of a bed",
        description="Take a plant out of a bed: all of it, or --count of it.",
    );
    c.add_argument("plant", help="the plant to take out");
    c.add_argument("bed", help="the bed it is in");
    c.add_argument("-n", "--count", type=int, default=0, help="how many to take out (default all)");

    sub.add_parser(
        "water",
        help="list what needs water today",
        description="List the plantings that need water today, and how many days late each is.",
    );

    c = sub.add_parser(
        "watered",
        help="record that a bed was watered",
        description="Record that a bed, or one plant in it, was watered.",
    );
    c.add_argument("bed", help="the bed that was watered");
    c.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    c.add_argument(
        "--on",
        metavar="DATE",
        type=iso_day,
        default="",
        help="the date it was watered (default today)",
    );

    sub.add_parser(
        "harvest",
        help="list what is ready to harvest",
        description="List the plantings that are ready to harvest today.",
    );

    c = sub.add_parser(
        "fits",
        help="what can go in a bed",
        description="Say what can go in a bed, given what is already there: plants that help or "
            "are helped by its plants, plants that are fine, and plants to avoid.",
    );
    c.add_argument("bed", help="the bed");

    c = sub.add_parser(
        "affected",
        help="what removing a plant affects",
        description="List every planting that a plant helps, every planting those help, and so on, "
            "each once: what loses a helper if the plant is removed.",
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument("--bed", default="", help="only its planting in this bed");

    sub.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the garden assistant in plain words. It needs OPENAI_API_KEY. Type "
            "'quit' or press Ctrl-D to end.",
    );
    return p;
}

impl iso_day(text: str) -> str {
    if text == "" {
        return "";
    }
    try {
        return date.fromisoformat(text.strip()).isoformat();
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2026-05-01");
    }
}

impl run(argv: list[str]) -> int {
    args = build_parser().parse_args(argv);
    command: str = args.command;
    open_garden(GARDEN_FILE);
    try {
        today = date.fromisoformat(str(args.today)) if str(args.today) else date.today();
        if command == "chat" {
            return chat(today);
        }
        if command == "beds" {
            print(
                describe_beds()
                    if all_beds()
                    else "No beds yet. Add one with: plotkeeper add-bed NAME ROOM",
            );
        } elif command == "add-bed" {
            b = add_bed(str(args.name), int(args.room));
            save_garden();
            print(f"Added {b.name}, with room for {b.room}.");
        } elif command == "remove-bed" {
            gone = remove_bed(str(args.name));
            save_garden();
            print(f"Removed {gone}.");
        } elif command == "plants" {
            print(describe_plants());
        } elif command == "add-plant" {
            p = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
            save_garden();
            print(
                f"Added {p.name}: water every {p.water_every} days, harvest after "
                f"{p.harvest_after} days.",
            );
        } elif command == "pairs" {
            print(describe_pairs(str(args.plant)));
        } elif command == "add-pair" {
            pr = add_pair(str(args.first), str(args.kind), str(args.second));
            save_garden();
            print(f"Noted: {pr.first} {pr.kind} {pr.second}.");
        } elif command == "plant" {
            on = str(args.on) or today.isoformat();
            pl = plant_in(str(args.plant), str(args.bed), int(args.count), on, bool(args.anyway));
            save_garden();
            print(f"Planted {pl.count} {plant_of(pl).name} in {bed_of(pl).name} on {pl.planted}.");
        } elif command == "unplant" {
            taken = unplant(str(args.plant), str(args.bed), int(args.count));
            save_garden();
            print(
                f"Took out {taken} {find_plant(str(args.plant)).name} from "
                f"{find_bed(str(args.bed)).name}.",
            );
        } elif command == "water" {
            print(describe_water(today));
        } elif command == "watered" {
            on = str(args.on) or today.isoformat();
            n = water(str(args.bed), str(args.plant), on);
            save_garden();
            print(
                f"Watered {n} planting{'s' if n != 1 else ''} in {find_bed(str(args.bed)).name} on "
                f"{check_date(on)}.",
            );
        } elif command == "harvest" {
            print(describe_harvest(today));
        } elif command == "fits" {
            print(describe_fits(str(args.bed)));
        } elif command == "affected" {
            print(describe_affected(str(args.plant), str(args.bed)));
        }
    } except (NoSuchName, Refused) as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}
