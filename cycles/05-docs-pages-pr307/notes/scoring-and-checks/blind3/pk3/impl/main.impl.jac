impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Keep track of a vegetable garden: beds, plantings, companions and watering. "
            + "The garden is kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (no such bed or plant), "
            + "2 for a wrong command line, 3 when the garden refuses a change "
            + "(no room, or a harmful neighbour without --yes).",
    );
    subs = p.add_subparsers(dest="command", metavar="COMMAND");
    subs.required = True;
    subs.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List the beds, their room, and what is planted in each.",
    );
    c = subs.add_parser(
        "add-bed", help="add a bed", description="Add a bed with room for a number of plants."
    );
    c.add_argument("name", help="the bed's name, e.g. 'bed 2'");
    c.add_argument("room", type=int, help="how many plants fit in it");
    c = subs.add_parser(
        "remove-bed",
        help="remove a bed and everything planted in it",
        description="Remove a bed and every planting in it.",
    );
    c.add_argument("name", help="the bed's name");
    subs.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List the plants, with their days between watering and days to harvest.",
    );
    c = subs.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
    );
    c.add_argument("name", help="the plant's name, e.g. 'kale'");
    c.add_argument("water_days", type=int, help="days between watering");
    c.add_argument("harvest_days", type=int, help="days from planting to harvest");
    subs.add_parser(
        "pairs",
        help="list which plants help or harm which",
        description="List which plants help or harm which when they share a bed.",
    );
    c = subs.add_parser(
        "add-pair",
        help="say that one plant helps or harms another",
        description="Say that one plant helps or harms another when they share a bed.",
    );
    c.add_argument("first", help="the plant that helps or harms");
    c.add_argument("relation", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("second", help="the plant it helps or harms");
    c = subs.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant a number of one plant in a bed. A plant that harms, or is harmed by, "
            "something already in the bed is refused unless --yes is given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=1, help="how many (default 1)");
    c.add_argument("--date", default="", help="the day it was planted, YYYY-MM-DD (default today)");
    c.add_argument(
        "--yes", action="store_true", help="plant even next to a plant it harms or that harms it"
    );
    c = subs.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take plants out of a bed, oldest first.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=0, help="how many (default all of them)");
    c = subs.add_parser(
        "watered",
        help="record that plants were watered",
        description="Record that a plant in a bed, or the whole bed, was watered.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument(
        "plant", nargs="?", default="all", help="the plant's name (default: everything in the bed)"
    );
    c.add_argument("--date", default="", help="the day, YYYY-MM-DD (default today)");
    c = subs.add_parser(
        "water",
        help="what needs water today",
        description="List the plantings that need water today: those whose days between watering "
            "have passed since they were last watered or planted.",
    );
    c.add_argument("--date", default="", help="the day to ask about, YYYY-MM-DD (default today)");
    c = subs.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List the plantings whose days to harvest have passed.",
    );
    c.add_argument("--date", default="", help="the day to ask about, YYYY-MM-DD (default today)");
    c = subs.add_parser(
        "fits",
        help="what can go in a bed, given what is there",
        description="List what can go in a bed given what is already in it: plants that help or "
            "are helped by its plants first, then the rest, then those that would harm or be "
            "harmed.",
    );
    c.add_argument("bed", help="the bed's name");
    c = subs.add_parser(
        "affected",
        help="what is affected if a plant is removed",
        description="List every planting the plant helps, every planting those help, and so on, in "
            "the same bed: what loses help if the plant is removed.",
    );
    c.add_argument("plant", help="the plant's name");
    c.add_argument("--bed", default="", help="only the plant in this bed (default: in every bed)");
    subs.add_parser(
        "chat",
        help="talk to the assistant",
        description="Talk to the garden assistant in plain words. It needs OPENAI_API_KEY. Type "
            "'exit' or press Ctrl-D to end.",
    );
    return p;
}

impl today_or(day: str) -> str {
    return day or date.today().isoformat();
}

impl run(argv: list[str], path: str) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
    command: str = args.command;
    if command == "chat" {
        return chat(path);
    }
    try {
        g = load_garden(path);
        changed = run_command(g, command, args);
        if changed {
            save_garden(g, path);
        }
    } except WrongName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 1;
    } except BadValue as e {
        print(f"plotkeeper {command}: {e}", file=sys.stderr);
        return 2;
    } except Clash as e {
        print(f"plotkeeper: {e}; add --yes to plant it anyway", file=sys.stderr);
        return 3;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return 3;
    }
    return 0;
}

impl run_command(g: Garden, command: str, args: any) -> bool {
    if command == "beds" {
        print(show_beds(list_beds(g)));
        return False;
    }
    if command == "add-bed" {
        b = add_bed(g, str(args.name), int(args.room));
        print(f"added {b.name}, room for {b.room}");
        return True;
    }
    if command == "remove-bed" {
        b = remove_bed(g, str(args.name));
        print(f"removed {b.name} and the {b.used} plants in it");
        return True;
    }
    if command == "plants" {
        print(show_plants(list_plants(g)));
        return False;
    }
    if command == "add-plant" {
        p = add_plant(g, str(args.name), int(args.water_days), int(args.harvest_days));
        print(f"added {p.name}: water every {p.water_days} days, harvest after {p.harvest_days}");
        return True;
    }
    if command == "pairs" {
        print(show_pairs(list_pairs(g)));
        return False;
    }
    if command == "add-pair" {
        v = add_pair(g, str(args.first), str(args.relation), str(args.second));
        print(f"noted: {v.first} {v.relation} {v.second}");
        return True;
    }
    if command == "plant" {
        put = plant(
            g,
            str(args.bed),
            str(args.plant),
            int(args.count),
            today_or(str(args.date)),
            bool(args.yes),
        );
        print(f"planted {args.count} {put.plant} in {put.bed} on {put.planted}");
        return True;
    }
    if command == "unplant" {
        gone = unplant(g, str(args.bed), str(args.plant), int(args.count));
        print(f"took out {sum([v.count for v in gone])} {gone[0].plant} from {gone[0].bed}");
        return True;
    }
    if command == "watered" {
        done = mark_watered(g, str(args.bed), str(args.plant), today_or(str(args.date)));
        print(
            "watered "
                + ", ".join([f"{v.plant} in {v.bed}" for v in done])
                + f" on {done[0].watered}",
        );
        return True;
    }
    if command == "water" {
        print(show_water(needs_water(g, today_or(str(args.date)))));
        return False;
    }
    if command == "harvest" {
        print(show_harvest(ready_to_harvest(g, today_or(str(args.date)))));
        return False;
    }
    if command == "fits" {
        print(show_fit(what_fits(g, str(args.bed))));
        return False;
    }
    if command == "affected" {
        print(show_affected(str(args.plant), affected_by(g, str(args.plant), str(args.bed))));
        return False;
    }
    raise BadValue(f"unknown command {command}");
}
