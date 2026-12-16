impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and when each planting needs water. "
            "The garden is kept in plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (a bed or plant that is not "
            "there, or one that already is), 2 for a wrong command line, 3 when the garden refuses "
            "a change (no room, a plant that harms a neighbour without --force).\n\n"
            "Run 'plotkeeper COMMAND --help' for what a command takes.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;
    c = sub.add_parser(
        "beds",
        help="list the beds and what is in each",
        description="List every bed, its room, and what is planted in it.",
    );
    c = sub.add_parser(
        "bed",
        help="show one bed",
        description="Show one bed: its room and every planting in it, with when it was planted and "
            "last watered.",
    );
    c.add_argument("name", help="the bed's name, e.g. 'bed 2'");
    c = sub.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    c.add_argument("name", help="the new bed's name");
    c.add_argument("room", type=int, help="how many plants it has room for");
    c = sub.add_parser(
        "remove-bed",
        help="remove a bed and its plantings",
        description="Remove a bed, and every planting in it.",
    );
    c.add_argument("name", help="the bed's name");
    c = sub.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant the garden knows, with its days between watering and its "
            "days to harvest.",
    );
    c = sub.add_parser(
        "add-plant",
        help="teach the garden a new plant",
        description="Add a plant, with its days between watering and its days from planting to "
            "harvest.",
    );
    c.add_argument("name", help="the plant's name, e.g. 'kale'");
    c.add_argument("water_every", type=int, metavar="WATER_DAYS", help="days between watering");
    c.add_argument(
        "harvest_after", type=int, metavar="HARVEST_DAYS", help="days from planting to harvest"
    );
    c = sub.add_parser(
        "companions",
        help="which plants help or harm each other",
        description="List which plants help and which harm each other when they share a bed: every "
            "pair, or those of one plant.",
    );
    c.add_argument("plant", nargs="?", default="", help="only this plant's pairs");
    c = sub.add_parser(
        "relate",
        help="say that one plant helps or harms another",
        description="Add a pair: PLANT helps OTHER, or PLANT harms OTHER, when they share a bed. "
            "Example: plotkeeper relate dill helps cabbage",
    );
    c.add_argument("plant", help="the plant that helps or harms");
    c.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("other", help="the plant it helps or harms");
    c = sub.add_parser(
        "plant",
        help="put plants in a bed",
        description="Plant COUNT of a plant in a bed. It refuses when the bed has no room, and "
            "when the plant harms or is harmed by something already in the bed, unless --force is "
            "given.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=1, help="how many (default 1)");
    c.add_argument(
        "--date",
        type=date_arg,
        default=None,
        help="the day it was planted, YYYY-MM-DD (default today)",
    );
    c.add_argument(
        "--force", action="store_true", help="plant even next to a plant it harms or that harms it"
    );
    c = sub.add_parser(
        "remove",
        help="take plants out of a bed",
        description="Take COUNT of a plant out of a bed, the most recently planted first; all of "
            "them when COUNT is left out.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", help="the plant's name");
    c.add_argument("count", type=int, nargs="?", default=0, help="how many (default all)");
    c = sub.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        description="Record that every planting in a bed, or only those of one plant, was watered.",
    );
    c.add_argument("bed", help="the bed's name");
    c.add_argument("plant", nargs="?", default="", help="only this plant");
    c.add_argument(
        "--date",
        type=date_arg,
        default=None,
        help="the day it was watered, YYYY-MM-DD (default today)",
    );
    c = sub.add_parser(
        "water",
        help="what needs water today",
        description="List every planting whose days between watering have passed since it was last "
            "watered (or planted).",
    );
    c.add_argument(
        "--date", type=date_arg, default=None, help="ask about this day, YYYY-MM-DD (default today)"
    );
    c = sub.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List every planting whose days to harvest have passed since it was planted.",
    );
    c.add_argument(
        "--date", type=date_arg, default=None, help="ask about this day, YYYY-MM-DD (default today)"
    );
    c = sub.add_parser(
        "fits",
        help="what can go in a bed",
        description="Say what can go in a bed, given what is already there: plants that help or "
            "are helped by its plants, plants with no pair there, and plants to keep out because "
            "they harm or are harmed by one of its plants.",
    );
    c.add_argument("bed", help="the bed's name");
    c = sub.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="If PLANT were removed, list every planting it helps, every planting those "
            "help, and so on, each once. Plants help only plants that share their bed.",
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument("--bed", default="", help="only remove it from this bed");
    c = sub.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Start a conversation with the garden assistant, which reads and changes the "
            "garden when asked. It needs OPENAI_API_KEY in the environment. Type 'quit', or end "
            "the input, to stop.",
    );
    return p;
}

impl date_arg(text: str) -> date {
    try {
        return parse_day(text);
    } except ValueError as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}

impl day_of(given: date | None) -> date {
    if given is None {
        return date.today();
    }
    return given;
}

impl show_beds(g: Garden) -> int {
    beds = g.beds();
    if not beds {
        print("No beds yet. Add one with: plotkeeper add-bed NAME ROOM");
        return EXIT_OK;
    }
    for b in beds {
        inside = ", ".join([f"{t.count} {t.plant().name}" for t in b.plantings()]) or "empty";
        print(f"{b.name}: {b.used()}/{b.room} - {inside}");
    }
    return EXIT_OK;
}

impl show_bed(g: Garden, name: str) -> int {
    b = g.bed(name);
    print(f"{b.name}: room for {b.room}, {b.used()} planted, {b.free()} free");
    for t in b.plantings() {
        print(f"  {t.count} {t.plant().name}, planted {t.planted}, watered {t.watered}");
    }
    return EXIT_OK;
}

impl show_plants(g: Garden) -> int {
    for p in g.plants() {
        print(f"{p.name}: water every {p.water_every} days, harvest after {p.harvest_after} days");
    }
    return EXIT_OK;
}

impl show_companions(g: Garden, name: str) -> int {
    plants = g.plants();
    if name != "" {
        plants = [g.plant(name)];
    }
    lines: list[str] = [];
    for p in plants {
        for q in p.helps() {
            lines.append(f"{p.name} helps {q.name}");
        }
        for q in p.harms() {
            lines.append(f"{p.name} harms {q.name}");
        }
        if name != "" {
            for q in p.helped_by() {
                lines.append(f"{q.name} helps {p.name}");
            }
            for q in p.harmed_by() {
                lines.append(f"{q.name} harms {p.name}");
            }
        }
    }
    if not lines {
        print("No pairs known.");
    }
    for line in lines {
        print(line);
    }
    return EXIT_OK;
}

impl run(argv: list[str], folder: str = "") -> int {
    parser = build_parser();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else EXIT_OK;
    }
    command: str = args.command;
    if command == "chat" {
        try {
            return run_chat(folder);
        } except GardenError as e {
            print(f"plotkeeper: {e}", file=sys.stderr);
            return EXIT_REFUSED;
        }
    }
    try {
        g = load_garden(folder);
        if command == "beds" {
            return show_beds(g);
        }
        if command == "bed" {
            return show_bed(g, args.name);
        }
        if command == "plants" {
            return show_plants(g);
        }
        if command == "companions" {
            return show_companions(g, args.plant);
        }
        if command == "water" {
            print(water_text(g, day_of(args.date)));
            return EXIT_OK;
        }
        if command == "harvest" {
            print(harvest_text(g, day_of(args.date)));
            return EXIT_OK;
        }
        if command == "fits" {
            print(fits_text(g, args.bed));
            return EXIT_OK;
        }
        if command == "affected" {
            print(affected_text(g, args.plant, args.bed));
            return EXIT_OK;
        }
        if command == "add-bed" {
            b = g.add_bed(args.name, args.room);
            g.save();
            print(f"Added {b.name}, with room for {b.room}.");
            return EXIT_OK;
        }
        if command == "remove-bed" {
            b = g.bed(args.name);
            bed_name = b.name;
            gone = g.remove_bed(bed_name);
            g.save();
            print(f"Removed {bed_name} and its {gone} planting(s).");
            return EXIT_OK;
        }
        if command == "add-plant" {
            p = g.add_plant(args.name, args.water_every, args.harvest_after);
            g.save();
            print(
                f"Added {p.name}: water every {p.water_every} days, harvest after "
                f"{p.harvest_after} days.",
            );
            return EXIT_OK;
        }
        if command == "relate" {
            said = g.relate(args.plant, args.kind, args.other);
            g.save();
            print(said[0].upper() + said[1:] + ".");
            return EXIT_OK;
        }
        if command == "plant" {
            b = g.bed(args.bed);
            p = g.plant(args.plant);
            warned = g.conflicts(b, p);
            t = g.put(b.name, p.name, args.count, day_of(args.date), args.force);
            g.save();
            for w in warned {
                print(f"Warning: {w}.");
            }
            print(
                f"Planted {args.count} {p.name} in {b.name} on {t.planted}; {b.name} now holds "
                f"{b.used()}/{b.room}.",
            );
            return EXIT_OK;
        }
        if command == "remove" {
            b = g.bed(args.bed);
            p = g.plant(args.plant);
            taken = g.take_out(b.name, p.name, args.count);
            g.save();
            print(f"Took {taken} {p.name} out of {b.name}.");
            return EXIT_OK;
        }
        if command == "watered" {
            b = g.bed(args.bed);
            n = g.record_watering(b.name, args.plant, day_of(args.date));
            g.save();
            print(f"Recorded watering of {n} planting(s) in {b.name}.");
            return EXIT_OK;
        }
    } except WrongName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_WRONG_NAME;
    } except Refused as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_REFUSED;
    } except GardenError as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return EXIT_REFUSED;
    }
    print(f"plotkeeper: unknown command {command}", file=sys.stderr);
    return EXIT_USAGE;
}
