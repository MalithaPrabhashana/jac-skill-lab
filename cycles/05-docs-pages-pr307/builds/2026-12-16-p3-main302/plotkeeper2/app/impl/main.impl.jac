impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description=ABOUT,
        epilog=STATUSES,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    subs = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    subs.required = True;
    subs.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List the beds, how full each is, and its plantings.",
    );
    a = subs.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    a.add_argument("name", help="the bed's name, such as 'bed 2'");
    a.add_argument("room", type=int, help="how many plants it has room for");
    a = subs.add_parser(
        "remove-bed",
        help="remove a bed and its plantings",
        description="Remove a bed, and everything planted in it.",
    );
    a.add_argument("name", help="the bed's name");
    subs.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest.",
    );
    a = subs.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
    );
    a.add_argument("name", help="the plant's name, such as 'kale'");
    a.add_argument(
        "--water-every", type=int, required=True, metavar="DAYS", help="days between watering"
    );
    a.add_argument(
        "--harvest-after",
        type=int,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );
    a = subs.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List the pairs: which plants help, and which harm, a plant they share a bed "
            "with.",
    );
    a.add_argument("plant", nargs="?", default="", help="only the pairs this plant is in");
    a = subs.add_parser(
        "pair",
        help="say that one plant helps or harms another",
        description="Say that PLANT helps or harms OTHER when they share a bed.",
    );
    a.add_argument("plant", help="the plant that helps or harms");
    a.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    a.add_argument("other", help="the plant it helps or harms");
    a.add_argument("--both-ways", action="store_true", help="OTHER helps or harms PLANT too");
    a = subs.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant COUNT of a plant in a bed. A plant that harms a plant already in the "
            "bed, or is harmed by one, is refused unless --anyway is given.",
    );
    a.add_argument("bed", help="the bed's name ('2' finds 'bed 2')");
    a.add_argument("plant", help="the plant, such as tomato");
    a.add_argument("count", type=int, nargs="?", default=1, help="how many (default 1)");
    a.add_argument(
        "--on", default="", metavar="DATE", help="the date planted, YYYY-MM-DD (default today)"
    );
    a.add_argument(
        "--anyway",
        action="store_true",
        help="plant it even next to a plant it harms or that harms it",
    );
    a = subs.add_parser(
        "unplant",
        help="take a plant out of a bed",
        description="Take COUNT of a plant out of a bed, the newest first; all of them when no "
            "COUNT is given.",
    );
    a.add_argument("bed", help="the bed's name");
    a.add_argument("plant", help="the plant");
    a.add_argument("count", type=int, nargs="?", default=0, help="how many (default all)");
    a = subs.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water on a day: those whose days between "
            "watering have passed since they were last watered.",
    );
    a.add_argument(
        "--on", default="", metavar="DATE", help="the day to ask about, YYYY-MM-DD (default today)"
    );
    a = subs.add_parser(
        "watered",
        help="record that a bed, or a plant in it, was watered",
        description="Record that the plantings of a bed, or only one plant's in it, were watered.",
    );
    a.add_argument("bed", help="the bed's name");
    a.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every planting in the bed)"
    );
    a.add_argument(
        "--on", default="", metavar="DATE", help="the day watered, YYYY-MM-DD (default today)"
    );
    a = subs.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed since they were planted.",
    );
    a.add_argument(
        "--on", default="", metavar="DATE", help="the day to ask about, YYYY-MM-DD (default today)"
    );
    a = subs.add_parser(
        "fits",
        help="what can go in a bed",
        description="List what can be planted in a bed, given what is already there: what it helps "
            "or is helped by, what is neutral, and what to keep out.",
    );
    a.add_argument("bed", help="the bed's name");
    a = subs.add_parser(
        "impact",
        help="what removing a plant affects",
        description="If PLANT were removed: every planting it helps in its bed, every planting "
            "those help, and so on, each listed once.",
    );
    a.add_argument("plant", help="the plant that would be removed");
    a.add_argument("--bed", default="", help="only its planting in this bed");
    subs.add_parser(
        "chat",
        help="talk to the gardening assistant",
        description="Talk to the assistant in plain words: it reads and changes the garden when "
            "asked. Needs OPENAI_API_KEY. Type 'quit' or press Ctrl-D to end.",
    );
    return p;
}

impl day_or_today(given: str) -> str {
    if given {
        return parse_day(given).isoformat();
    }
    return today().isoformat();
}

impl run_command(args: any, path: str) -> str {
    cmd = str(args.command);
    if cmd == "beds" {
        return beds_text();
    } elif cmd == "plants" {
        return plants_text();
    } elif cmd == "pairs" {
        return pairs_text(str(args.plant));
    } elif cmd == "water" {
        return water_text(day_or_today(str(args.on)));
    } elif cmd == "harvest" {
        return harvest_text(day_or_today(str(args.on)));
    } elif cmd == "fits" {
        return fits_text(str(args.bed));
    } elif cmd == "impact" {
        return impact_text(str(args.plant), str(args.bed));
    }
    said = "";
    if cmd == "add-bed" {
        said = add_bed(str(args.name), int(args.room));
    } elif cmd == "remove-bed" {
        said = remove_bed(str(args.name));
    } elif cmd == "add-plant" {
        said = add_plant(str(args.name), int(args.water_every), int(args.harvest_after));
    } elif cmd == "pair" {
        said = add_pair(str(args.plant), str(args.kind), str(args.other), bool(args.both_ways));
    } elif cmd == "plant" {
        said = plant_in(
            str(args.bed),
            str(args.plant),
            int(args.count),
            day_or_today(str(args.on)),
            bool(args.anyway),
        );
    } elif cmd == "unplant" {
        said = unplant(str(args.bed), str(args.plant), int(args.count));
    } elif cmd == "watered" {
        said = mark_watered(str(args.bed), str(args.plant), day_or_today(str(args.on)));
    } else {
        raise BadValue(f"unknown command '{cmd}'");
    }
    save_garden(path);
    return said;
}

impl fail(message: str, status: int) {
    print(f"plotkeeper: {message}", file=sys.stderr);
    sys.exit(status);
}
