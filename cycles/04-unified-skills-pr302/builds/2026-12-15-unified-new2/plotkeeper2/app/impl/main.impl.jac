impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Keep track of a vegetable garden: its beds, what is planted where and when, "
            "which plants help or harm each other, and what needs water. The garden is kept in "
            "plotkeeper.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
            "refuses), 2 for a wrong command line. `plotkeeper COMMAND --help` explains a command.",
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");

    c = cmds.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List every bed, its room, and its plantings.",
    );

    c = cmds.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with a name and room for a number of plants.",
    );
    c.add_argument("name", help="the bed's name, such as 'bed 2'");
    c.add_argument("room", type=int, help="how many plants fit in it");

    c = cmds.add_parser(
        "remove-bed",
        help="remove a bed and its plantings",
        description="Remove a bed, and everything planted in it.",
    );
    c.add_argument("name", help="the bed's name");

    c = cmds.add_parser(
        "plants",
        help="list the plants the garden knows",
        description="List every plant with its days between watering and days to harvest.",
    );

    c = cmds.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant the garden can grow.",
    );
    c.add_argument("name", help="the plant's name, such as 'kale'");
    c.add_argument(
        "--water-every", type=int, required=True, metavar="DAYS", help="days between waterings"
    );
    c.add_argument(
        "--harvest-days",
        type=int,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );

    c = cmds.add_parser(
        "relations",
        help="list which plants help or harm which",
        description="List which plants help or harm each other when they share a bed; with PLANT, "
            "only those about it.",
    );
    c.add_argument("plant", nargs="?", default="", help="only the relations of this plant");

    c = cmds.add_parser(
        "relate",
        help="say that one plant helps or harms another",
        description="Say that PLANT helps or harms OTHER when they share a bed.",
    );
    c.add_argument("plant", help="the plant that helps or harms");
    c.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    c.add_argument("other", help="the plant it helps or harms");

    c = cmds.add_parser(
        "plant",
        help="plant something in a bed",
        description="Plant COUNT of PLANT in BED. Refuses, with exit status 1, to plant next to a "
            "plant it harms or that harms it, unless --anyway is given.",
    );
    c.add_argument("plant", help="what to plant");
    c.add_argument("bed", help="the bed to plant it in");
    c.add_argument("-n", "--count", type=int, default=1, help="how many (default 1)");
    c.add_argument(
        "--date", default="", metavar="YYYY-MM-DD", help="the day it was planted (default today)"
    );
    c.add_argument(
        "--anyway",
        action="store_true",
        help="plant it even next to a plant it harms or that harms it",
    );

    c = cmds.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take COUNT of PLANT out of BED, the most recent planted first; all of them "
            "without --count.",
    );
    c.add_argument("plant", help="what to take out");
    c.add_argument("bed", help="the bed to take it from");
    c.add_argument("-n", "--count", type=int, default=0, help="how many (default all)");

    c = cmds.add_parser(
        "watered",
        help="record that a bed was watered",
        description="Record that BED, or only the PLANT in it, was watered.",
    );
    c.add_argument("bed", help="the bed that was watered");
    c.add_argument("plant", nargs="?", default="", help="only this plant in the bed");
    c.add_argument(
        "--date", default="", metavar="YYYY-MM-DD", help="the day it was watered (default today)"
    );

    c = cmds.add_parser(
        "water",
        help="what needs water today",
        description="List every planting that needs water today (or on --date): those whose days "
            "between watering have passed since they were last watered.",
    );
    c.add_argument(
        "--date", default="", metavar="YYYY-MM-DD", help="the day to ask about (default today)"
    );

    c = cmds.add_parser(
        "harvest",
        help="what is ready to harvest",
        description="List every planting that is ready to harvest today (or on --date): those "
            "planted at least their days to harvest ago.",
    );
    c.add_argument(
        "--date", default="", metavar="YYYY-MM-DD", help="the day to ask about (default today)"
    );

    c = cmds.add_parser(
        "fits",
        help="what can go in a bed, given what is there",
        description="List the plants that can go in BED without harming, or being harmed by, what "
            "is already there, those that help or are helped by its plants first; and the plants "
            "kept out, with why.",
    );
    c.add_argument("bed", help="the bed to ask about");

    c = cmds.add_parser(
        "companions",
        help="what can go next to a plant",
        description="List the plants PLANT helps, the plants that help it, and the plants to keep "
            "away from it.",
    );
    c.add_argument("plant", help="the plant to ask about");

    c = cmds.add_parser(
        "affected",
        help="what removing a plant would affect",
        description="If PLANT were removed, list every planting it helps in the beds it shares, "
            "every planting those help, and so on however far it goes, each once. Nothing is "
            "changed.",
    );
    c.add_argument("plant", help="the plant that would be removed");
    c.add_argument("--bed", default="", help="only the PLANT in this bed would be removed");

    c = cmds.add_parser(
        "chat",
        help="talk to the garden assistant",
        description="Talk to the assistant in plain words, such as 'put three tomatoes in bed 2' "
            "or 'what needs water today?'. It reads and changes the garden only as you ask, and "
            "remembers the conversation until the chat ends. Needs OPENAI_API_KEY in the "
            "environment. Type 'quit' or press Ctrl-D to stop.",
    );
    c.add_argument(
        "--show-actions",
        action="store_true",
        help="show each action the assistant takes on the garden",
    );

    return p;
}

impl say_error(message: str) {
    print(f"plotkeeper: {message}", file=sys.stderr);
}

impl show_beds {
    found = beds();
    if not found {
        print("No beds yet. Add one with `plotkeeper add-bed NAME ROOM`.");
        return;
    }
    for b in found {
        print(f"{b.name}  (room for {b.room}, {free(b)} free)");
        held = plantings_in(b);
        if not held {
            print("  nothing planted");
        }
        for p in held {
            print(f"  {p.count} {plant_of(p).name}, planted {p.planted}, last watered {p.watered}");
        }
    }
}

impl show_plants {
    print(f"{'plant':<12} {'water every':>12} {'harvest after':>14}");
    for p in plants() {
        print(
            f"{p.name:<12} {str(p.water_every) + ' days':>12} {str(p.harvest_days) + ' days':>14}"
        );
    }
}

impl show_relations(plant_name: str) {
    chosen = plants();
    if plant_name != "" {
        chosen = [find_plant(plant_name)];
    }
    lines: list[str] = [];
    for p in plants() {
        for other in [p ->:Helps:->] {
            if p in chosen or other in chosen {
                lines.append(f"{p.name} helps {other.name}");
            }
        }
        for other in [p ->:Harms:->] {
            if p in chosen or other in chosen {
                lines.append(f"{p.name} harms {other.name}");
            }
        }
    }
    if not lines {
        print("No relations known.");
    }
    for line in sorted(lines) {
        print(line);
    }
}

impl act(args: any) -> int {
    command: str = args.command;
    if command == "beds" {
        show_beds();
    } elif command == "add-bed" {
        b = make_bed(str(args.name), int(args.room));
        keep();
        print(f"Added {b.name}, with room for {b.room}.");
    } elif command == "remove-bed" {
        named = find_bed(str(args.name)).name;
        gone = drop_bed(named);
        keep();
        print(f"Removed {named} and {gone} planting(s) in it.");
    } elif command == "plants" {
        show_plants();
    } elif command == "add-plant" {
        added = make_plant(str(args.name), int(args.water_every), int(args.harvest_days));
        keep();
        print(
            f"Added {added.name}: water every {added.water_every} days, ready {added.harvest_days} "
            f"days after planting.",
        );
    } elif command == "relations" {
        show_relations(str(args.plant));
    } elif command == "relate" {
        said = relate(str(args.plant), str(args.kind), str(args.other));
        keep();
        print(said[0].upper() + said[1:] + ".");
    } elif command == "plant" {
        planting = put(
            str(args.plant), str(args.bed), int(args.count), str(args.date), bool(args.anyway)
        );
        keep();
        print(
            f"Planted {int(args.count)} {plant_of(planting).name} in "
            f"{describe(planting).split(' in ', 1)[1]}.",
        );
    } elif command == "unplant" {
        took = pull(str(args.plant), str(args.bed), int(args.count));
        keep();
        print(f"Took out {took} {find_plant(str(args.plant)).name}.");
    } elif command == "watered" {
        done = water_bed(str(args.bed), str(args.plant), str(args.date));
        keep();
        for w in done {
            print(f"Watered {describe(w)}.");
        }
        if not done {
            print("Nothing is planted there to water.");
        }
    } elif command == "water" {
        due = needs_water(str(args.date));
        if not due {
            print("Nothing needs water.");
        }
        for d in due {
            print(f"{describe(d)}: last watered {d.watered}, due {water_due(d)}");
        }
    } elif command == "harvest" {
        ripe = ready_to_harvest(str(args.date));
        if not ripe {
            print("Nothing is ready to harvest.");
        }
        for r in ripe {
            print(f"{describe(r)}: ready since {harvest_due(r)}");
        }
    } elif command == "fits" {
        fit = fits_in(str(args.bed));
        print(f"{fit.bed} has room for {fit.free} more.");
        if fit.free == 0 {
            print("It is full, so nothing more can go in until something comes out.");
        }
        print("Can go in:");
        for f in fit.fits {
            notes: list[str] = [];
            if f.helps {
                notes.append("helps " + ", ".join(f.helps));
            }
            if f.helped_by {
                notes.append("helped by " + ", ".join(f.helped_by));
            }
            print(f"  {f.plant}" + (f" ({'; '.join(notes)})" if notes else ""));
        }
        if fit.kept_out {
            print("Keep out:");
            for k in fit.kept_out {
                print(f"  {k}");
            }
        }
    } elif command == "companions" {
        c = companions_of(str(args.plant));
        print(f"{c.plant} helps: {', '.join(c.helps) or 'nothing known'}");
        print(f"{c.plant} is helped by: {', '.join(c.helped_by) or 'nothing known'}");
        print(f"Keep away from {c.plant}: {', '.join(c.keep_away) or 'nothing known'}");
        print(f"Any other plant can go next to {c.plant}.");
    } elif command == "chat" {
        return chat(bool(args.show_actions));
    } elif command == "affected" {
        hit = affected_by(str(args.plant), str(args.bed));
        if not hit {
            print("Nothing else would be affected.");
        }
        for h in hit {
            print(describe(h));
        }
    }
    return 0;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
    if args.command is None {
        parser.print_help();
        return 2;
    }
    try {
        open_garden();
        return act(args);
    } except BadDate as e {
        say_error(str(e));
        return 2;
    } except UnknownName as e {
        say_error(str(e));
        return 1;
    } except Refused as e {
        say_error(str(e));
        return 1;
    }
}
