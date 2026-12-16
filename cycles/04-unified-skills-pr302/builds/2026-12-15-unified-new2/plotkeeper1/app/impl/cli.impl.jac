impl count_arg(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}' should be 1 or more");
    }
    return n;
}

impl size_arg(text: str) -> int {
    return count_arg(text);
}

impl build_parser -> argparse.ArgumentParser {
    raw = argparse.RawDescriptionHelpFormatter;
    top = argparse.ArgumentParser(
        prog="plotkeeper",
        description="Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
            "and when, which plants help or harm each other, and when each planting needs "
            "water.\n\n"
            "The garden is kept in plotkeeper.json in the current folder.\n"
            "Run `plotkeeper chat` to talk to the assistant, or use the commands below.\n"
            "`plotkeeper COMMAND --help` explains a command.",
        epilog=EXIT_HELP,
        formatter_class=raw,
    );
    dated = argparse.ArgumentParser(add_help=False);
    dated.add_argument(
        "--today",
        metavar="DATE",
        default="",
        help="the day to count from, as YYYY-MM-DD (default: today)",
    );
    cmds = top.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    cmds.required = True;
    one = cmds.add_parser(
        "beds",
        help="list the beds and what is planted in each",
        description="List every bed: its size, how many places are used, and each planting in it.",
        epilog=EXIT_HELP,
    );
    one = cmds.add_parser(
        "show",
        help="show one bed",
        description="Show one bed: its size and each planting in it.",
        epilog=EXIT_HELP,
    );
    one.add_argument("bed", help="the bed's name");
    one = cmds.add_parser(
        "add-bed",
        help="add a bed",
        description="Add a bed with room for SIZE plants.",
        epilog=EXIT_HELP,
    );
    one.add_argument("name", help="the bed's name, such as 'bed 1'");
    one.add_argument("size", type=size_arg, help="how many plants it has room for");
    one = cmds.add_parser(
        "remove-bed",
        help="remove a bed",
        description="Remove a bed. A bed that still holds plantings is removed only with --force, "
            "and its plantings with it.",
        epilog=EXIT_HELP,
    );
    one.add_argument("bed", help="the bed's name");
    one.add_argument("--force", action="store_true", help="remove it even if it holds plantings");
    one = cmds.add_parser(
        "plants",
        help="list the plants plotkeeper knows",
        description="List every plant: its days between watering and its days to harvest.",
        epilog=EXIT_HELP,
    );
    one = cmds.add_parser(
        "add-plant",
        help="add a kind of plant",
        description="Add a kind of plant, with how often it needs water and how long it takes to "
            "be ready.",
        epilog=EXIT_HELP,
    );
    one.add_argument("name", help="the plant's name, such as kale");
    one.add_argument(
        "--water", type=count_arg, required=True, metavar="DAYS", help="days between watering"
    );
    one.add_argument(
        "--harvest",
        type=count_arg,
        required=True,
        metavar="DAYS",
        help="days from planting to harvest",
    );
    one = cmds.add_parser(
        "pairs",
        help="list which plants help or harm each other",
        description="List which plants help and which harm each other when they share a bed: all "
            "of them, or those of one plant.",
        epilog=EXIT_HELP,
    );
    one.add_argument("plant", nargs="?", default="", help="only the pairs of this plant");
    one = cmds.add_parser(
        "add-pair",
        help="record that one plant helps or harms another",
        description="Record that FIRST helps (or harms) SECOND when they share a bed, as in: "
            "plotkeeper add-pair basil helps tomato",
        epilog=EXIT_HELP,
    );
    one.add_argument("first", help="the plant that helps or harms");
    one.add_argument("kind", choices=["helps", "harms"], help="helps or harms");
    one.add_argument("second", help="the plant it helps or harms");
    one = cmds.add_parser(
        "plant",
        help="plant something in a bed",
        parents=[dated],
        description="Plant COUNT of a plant in a bed, planted today or on the --today date. If it "
            "would share the bed with a plant that harms it, or that it harms, it is planted only "
            "with --yes.",
        epilog=EXIT_HELP,
    );
    one.add_argument("bed", help="the bed's name");
    one.add_argument("plant", help="the plant's name");
    one.add_argument("count", type=count_arg, nargs="?", default=1, help="how many (default 1)");
    one.add_argument(
        "--yes", action="store_true", help="plant it even next to a plant it harms or that harms it"
    );
    one = cmds.add_parser(
        "unplant",
        help="take plants out of a bed",
        description="Take COUNT of a plant out of a bed, the most recently planted first; all of "
            "them when no COUNT is given.",
        epilog=EXIT_HELP,
    );
    one.add_argument("bed", help="the bed's name");
    one.add_argument("plant", help="the plant's name");
    one.add_argument("count", type=count_arg, nargs="?", default=0, help="how many (default all)");
    one = cmds.add_parser(
        "watered",
        help="record that a bed, or one plant in it, was watered",
        parents=[dated],
        description="Record that every planting in a bed, or only one plant's, was watered today "
            "(or on the --today date).",
        epilog=EXIT_HELP,
    );
    one.add_argument("bed", help="the bed's name");
    one.add_argument(
        "plant", nargs="?", default="", help="only this plant (default every planting in the bed)"
    );
    one = cmds.add_parser(
        "water",
        help="what needs water today",
        parents=[dated],
        description="List every planting that needs water today (or on the --today date): those "
            "whose days between watering have passed since they were last watered or planted. "
            "Record a watering with `plotkeeper watered BED`.",
        epilog=EXIT_HELP,
    );
    one = cmds.add_parser(
        "harvest",
        help="what is ready to harvest",
        parents=[dated],
        description="List every planting that is ready to harvest today (or on the --today date): "
            "those planted at least their days to harvest ago.",
        epilog=EXIT_HELP,
    );
    one = cmds.add_parser(
        "fits",
        help="what can go in a bed, given what is already there",
        description="List the plants that can go in a bed: there is room, and nothing in the bed "
            "harms them or is harmed by them. Those that help or are helped by what is there come "
            "first.",
        epilog=EXIT_HELP,
    );
    one.add_argument("bed", help="the bed's name");
    one = cmds.add_parser(
        "affected",
        help="what is affected if a plant is removed",
        description="If PLANT is removed, list what is affected: every planting that PLANT helps "
            "(a plant helps the plantings it shares a bed with), every planting those help, and so "
            "on however far it goes, each listed once.",
        epilog=EXIT_HELP,
    );
    one.add_argument("plant", help="the plant that would be removed");
    one.add_argument("--bed", default="", help="only remove it from this bed (default every bed)");
    one = cmds.add_parser(
        "chat",
        help="talk to the assistant",
        parents=[dated],
        description="Talk to Plotkeeper's assistant in plain words: \"put three tomatoes in bed "
            "2\", \"what can go next to the basil?\", \"what needs water today?\". It reads and "
            "changes the garden for you, asks before planting next to a plant that harms it, and "
            "asks when a request is unclear. It remembers the conversation until you type exit (or "
            "press Ctrl-D).\n\n"
            "It needs an OpenAI API key in OPENAI_API_KEY. The model is set in jac.toml "
            "([llm.openai] model), or by JAC_LLM_MODEL.",
        epilog=EXIT_HELP,
        formatter_class=raw,
    );
    return top;
}

impl fail(message: str, status: int) -> int {
    print(f"plotkeeper: {message}", file=sys.stderr);
    return status;
}

impl do_command(args: any) -> int {
    command: str = args.command;
    today_text: str = getattr(args, "today", "");
    day = parse_day(today_text);
    load_garden(GARDEN_FILE);
    match command {
        case "beds":
            beds = all_beds();
            if len(beds) == 0 {
                print("No beds yet. Add one with: plotkeeper add-bed NAME SIZE");
            }
            for bed in beds {
                print(describe_bed(bed));
            }
        case "show":
            print(describe_bed(find_bed(args.bed)));
        case "add-bed":
            bed = add_bed(args.name, args.size);
            save_garden();
            print(f"Added {bed.name}, with room for {bed.size}.");
        case "remove-bed":
            name = find_bed(args.bed).name;
            gone = remove_bed(args.bed, args.force);
            save_garden();
            print(f"Removed {name}" + (f" and its {gone} planting(s)." if gone > 0 else "."));
        case "plants":
            for p in all_plants() {
                print(
                    f"{p.name}: water every {p.water_every} day(s), ready {p.harvest_after} days "
                    f"after planting",
                );
            }
        case "add-plant":
            kind = add_plant(args.name, args.water, args.harvest);
            save_garden();
            print(
                f"Added {kind.name}: water every {kind.water_every} day(s), ready "
                f"{kind.harvest_after} days after planting.",
            );
        case "pairs":
            wanted: str = args.plant;
            lines = all_pairs() if wanted == "" else pairs_of(find_plant(wanted));
            if len(lines) == 0 {
                print("No pairs known for " + find_plant(wanted).name + ".");
            }
            for line in lines {
                print(line);
            }
        case "add-pair":
            line = add_pair(args.first, args.kind, args.second);
            save_garden();
            print(f"Recorded: {line}.");
        case "plant":
            try {
                spot = plant_in(args.bed, args.plant, args.count, day, args.yes);
            } except Refused as e {
                text = str(e);
                if "harms" in text {
                    return fail(f"not planted: {text}. Plant it anyway with --yes.", REFUSED);
                }
                return fail(f"not planted: {text}.", REFUSED);
            }
            save_garden();
            bed = bed_of(spot);
            plant = plant_of(spot);
            print(
                f"Planted {args.count} {plant.name} in {bed.name} ({used(bed)} of {bed.size} "
                f"places used).",
            );
        case "unplant":
            plant = find_plant(args.plant);
            bed = find_bed(args.bed);
            gone = unplant(args.bed, args.plant, args.count);
            save_garden();
            print(f"Took {gone} {plant.name} out of {bed.name}.");
        case "watered":
            bed = find_bed(args.bed);
            n = record_watering(args.bed, args.plant, day);
            save_garden();
            print(f"Recorded watering of {n} planting(s) in {bed.name} on {day.isoformat()}.");
        case "water":
            due = needs_water(day);
            if len(due) == 0 {
                print(f"Nothing needs water on {day.isoformat()}.");
            }
            for w in due {
                late = f", {w.late} day(s) late" if w.late > 0 else "";
                print(f"{w.bed}: {w.count} {w.plant} (last watered {w.last}{late})");
            }
        case "harvest":
            ripe = ready_to_harvest(day);
            if len(ripe) == 0 {
                print(f"Nothing is ready to harvest on {day.isoformat()}.");
            }
            for r in ripe {
                print(f"{r.bed}: {r.count} {r.plant} (planted {r.planted}, ready since {r.ready})");
            }
        case "fits":
            bed = find_bed(args.bed);
            room = room_in(args.bed);
            if room <= 0 {
                print(f"{bed.name} is full.");
            } else {
                print(f"{bed.name} has room for {room} more. These can go there:");
                for f in fits(args.bed) {
                    good = f" (good with {', '.join(f.friends)})" if len(f.friends) > 0 else "";
                    print(f"  {f.plant}{good}");
                }
            }
        case "affected":
            plant = find_plant(args.plant);
            hit = affected(args.plant, args.bed);
            if len(hit) == 0 {
                print(f"Removing {plant.name} affects nothing.");
            } else {
                print(f"Removing {plant.name} affects:");
            }
            for a in hit {
                print(f"  {a.bed}: {a.count} {a.plant} (helped by {a.via})");
            }
        case "chat":
            if not has_key() {
                return fail(
                    "the assistant needs an OpenAI API key: set OPENAI_API_KEY and run it again",
                    REFUSED,
                );
            }
            return chat(today_text);
        case _:
            return fail(f"unknown command '{command}'", BAD_LINE);
    }
    return OK;
}

impl run(argv: list[str]) -> int {
    line = build_parser();
    try {
        args = line.parse_args(argv);
    } except SystemExit as e {
        if e.code is None {
            return OK;
        }
        return int(e.code);
    }
    try {
        return do_command(args);
    } except WrongName as e {
        return fail(str(e), WRONG_NAME);
    } except BadValue as e {
        return fail(str(e), BAD_LINE);
    } except Refused as e {
        return fail(str(e), REFUSED);
    }
}
