impl commands -> list[Command] {
    return [
        Command(
            name="beds",
            args="",
            summary="List the beds, their room and what is planted in each",
            details="Each bed is shown with the places used of its room, then each planting in it\n"
                "with its number, how many, the plant and the day it was planted.",
        ),
        Command(
            name="add-bed",
            args="NAME ROOM",
            summary="Add a bed with room for ROOM plants",
            details="NAME is the bed's name; quote it if it has spaces (\"Bed 2\").\n"
                "ROOM is how many plants fit in it, a whole number of at least 1.",
            least=2,
            most=2,
        ),
        Command(
            name="remove-bed",
            args="NAME",
            summary="Remove a bed and everything planted in it",
            details="The bed and all its plantings are taken out of the garden.",
            least=1,
            most=1,
        ),
        Command(
            name="plants",
            args="",
            summary="List the plants Plotkeeper knows",
            details="Each plant with its days between watering and its days from planting to "
                "harvest.",
        ),
        Command(
            name="add-plant",
            args="NAME WATER HARVEST",
            summary="Teach Plotkeeper a plant",
            details="WATER is the days between waterings, HARVEST the days from planting to "
                "harvest.\n"
                "Example: plotkeeper add-plant kale 3 55",
            least=3,
            most=3,
        ),
        Command(
            name="pairs",
            args="",
            summary="List which plants help or harm which when they share a bed",
            details="Each line reads 'A helps B' or 'A harms B'.",
        ),
        Command(
            name="add-pair",
            args="A helps|harms B",
            summary="Record that A helps, or harms, B when they share a bed",
            details="A pair has a direction: 'basil helps tomato' says basil is good for tomato.\n"
                "Adding a pair that exists replaces it.\n"
                "Example: plotkeeper add-pair nasturtium helps cucumber",
            least=3,
            most=3,
        ),
        Command(
            name="plantings",
            args="",
            summary="List every planting",
            details="Each planting with its number, how many, the plant, the bed, the day it was\n"
                "planted and the day it was last watered.",
        ),
        Command(
            name="plant",
            args="PLANT BED [COUNT] [--date DATE] [--force]",
            summary="Plant COUNT (1 if left out) of PLANT in BED",
            details="The bed must have room for them. If PLANT harms a plant in the bed, or a "
                "plant\n"
                "there harms it, nothing is planted and the harm is shown: run it again with\n"
                "--force to plant anyway.\n"
                "--date DATE  the day it was planted, YYYY-MM-DD (today if left out)\n"
                "--force      plant even next to a plant it harms or is harmed by\n"
                "Example: plotkeeper plant tomato \"bed 2\" 3",
            least=2,
            most=3,
            flags=["--force"],
            valued=["--date"],
        ),
        Command(
            name="unplant",
            args="PLANT BED [COUNT]",
            summary="Take COUNT of PLANT out of BED (all of them if left out)",
            details="The newest plantings of PLANT in BED are taken first.",
            least=2,
            most=3,
        ),
        Command(
            name="watered",
            args="BED [PLANT] [--date DATE]",
            summary="Record that a bed, or one plant in it, was watered",
            details="--date DATE  the day it was watered, YYYY-MM-DD (today if left out)",
            least=1,
            most=2,
            valued=["--date"],
        ),
        Command(
            name="water",
            args="[--today DATE]",
            summary="Show what needs water today",
            details="A planting needs water when its plant's days between watering have passed\n"
                "since it was last watered (or planted).\n"
                "--today DATE  ask as if today were DATE, YYYY-MM-DD",
            valued=["--today"],
        ),
        Command(
            name="harvest",
            args="[--today DATE]",
            summary="Show what is ready to harvest today",
            details="A planting is ready when its plant's days to harvest have passed since it\n"
                "was planted.\n"
                "--today DATE  ask as if today were DATE, YYYY-MM-DD",
            valued=["--today"],
        ),
        Command(
            name="fits",
            args="BED",
            summary="Show what can go in a bed, given what is already there",
            details="Lists the bed's free room and every plant that neither harms nor is harmed "
                "by\n"
                "a plant in the bed, those that help or are helped by its plants first.",
            least=1,
            most=1,
        ),
        Command(
            name="affected",
            args="PLANT [--bed BED]",
            summary="Show what removing PLANT would affect",
            details="Every planting PLANT helps in its bed, every planting those help, and so on,\n"
                "each listed once. Nothing is removed.\n"
                "--bed BED  only the PLANT in that bed",
            least=1,
            most=1,
            valued=["--bed"],
        ),
        Command(
            name="chat",
            args="",
            summary="Talk to the Plotkeeper assistant",
            details="Ask in plain words: \"put three tomatoes in bed 2\", \"what can go next to "
                "the\n"
                "basil?\", \"what needs water today?\". The assistant changes the garden only "
                "when\n"
                "you ask it to, and asks before planting next to a plant that harms. Type 'quit'\n"
                "or press Ctrl-D to end. It needs OPENAI_API_KEY, from the environment or from a\n"
                ".env file in the current folder.",
        ),
    ];
}

impl find_command(name: str) -> Command | None {
    for c in commands() {
        if c.name == name {
            return c;
        }
    }
    return None;
}

impl main_help -> str {
    lines = [
        "Plotkeeper keeps track of a vegetable garden: its beds, what is planted where and",
        "when, which plants help or harm each other, and when each planting needs water.",
        "",
        "Usage: plotkeeper COMMAND [ARGUMENTS]",
        "       plotkeeper COMMAND --help",
        "",
        "Commands:",
    ];
    for c in commands() {
        lines.append(f"  {c.name.ljust(12)}{c.summary}");
    }
    lines.extend([
        "",
        "The garden is kept in plotkeeper.json in the current folder.",
        "Exit status: 0 when it worked, 1 for a wrong name, 2 for a wrong command line.",
    ]);
    return "\n".join(lines);
}

impl command_help(cmd: Command) -> str {
    usage = f"Usage: plotkeeper {cmd.name} {cmd.args}".rstrip();
    return f"{usage}\n\n{cmd.summary}.\n\n{cmd.details}";
}

impl parse(cmd: Command, args: list[str]) -> Parsed {
    parsed = Parsed();
    i = 0;
    while i < len(args) {
        word = args[i];
        if word.startswith("--") and len(word) > 2 {
            (key, eq, given) = word.partition("=");
            if key in cmd.flags and eq == "" {
                parsed.flags.add(key);
            } elif key in cmd.valued {
                if eq == "" {
                    if i + 1 >= len(args) {
                        raise BadCommandLine(f"{key} needs a value");
                    }
                    i += 1;
                    given = args[i];
                }
                parsed.values[key] = given;
            } else {
                raise BadCommandLine(f"{cmd.name} has no option {key}");
            }
        } else {
            parsed.words.append(word);
        }
        i += 1;
    }
    if len(parsed.words) < cmd.least {
        raise BadCommandLine(f"{cmd.name} needs {cmd.args}".rstrip());
    }
    if len(parsed.words) > cmd.most {
        extra = " ".join(parsed.words[cmd.most:]);
        raise BadCommandLine(f"{cmd.name} does not take '{extra}'");
    }
    return parsed;
}

impl whole_number(text: str, what: str) -> int {
    try {
        return int(text);
    } except ValueError {
        raise BadCommandLine(f"{what} is a whole number, not '{text}'");
    }
}

impl today_of(parsed: Parsed) -> date {
    if "--today" in parsed.values {
        return parse_day(parsed.values["--today"]);
    }
    return date.today();
}

impl perform(cmd: Command, parsed: Parsed) -> str {
    w = parsed.words;
    match cmd.name {
        case "beds":
            return beds_text();
        case "add-bed":
            bed = add_bed(w[0], whole_number(w[1], "ROOM"));
            return f"Added {bed.name}, with room for {bed.room}.";
        case "remove-bed":
            name = find_bed(w[0]).name;
            gone = remove_bed(w[0]);
            return f"Removed {name} and its {gone} plantings.";
        case "plants":
            return plants_text();
        case "add-plant":
            plant = add_plant(w[0], whole_number(w[1], "WATER"), whole_number(w[2], "HARVEST"));
            return f"Plotkeeper now knows {plant.name}: water every {plant.water_every} days, "
                f"ready after {plant.harvest_after}.";
        case "pairs":
            return pairs_text();
        case "add-pair":
            pair = add_pair(w[0], w[1], w[2]);
            save_garden();
            return f"Recorded: {pair.giver} {pair.kind} {pair.taker}.";
        case "plantings":
            return plantings_text();
        case "plant":
            count = whole_number(w[2], "COUNT") if len(w) > 2 else 1;
            planting = plant_in(
                w[0],
                w[1],
                count,
                on=parsed.values.get("--date", ""),
                force="--force" in parsed.flags,
            );
            return f"Planted {planting_text(planting)}.";
        case "unplant":
            count = whole_number(w[2], "COUNT") if len(w) > 2 else 0;
            plant = find_plant(w[0]);
            bed = find_bed(w[1]);
            taken = unplant(w[0], w[1], count);
            return f"Took {taken} {plant.name} out of {bed.name}.";
        case "watered":
            plant_name = w[1] if len(w) > 1 else "";
            done = record_watering(w[0], plant_name, on=parsed.values.get("--date", ""));
            if len(done) == 0 {
                return f"Nothing is planted in {find_bed(w[0]).name}.";
            }
            return "Watered:\n" + "\n".join([f"  {planting_text(p)}" for p in done]);
        case "water":
            return water_text(today_of(parsed));
        case "harvest":
            return harvest_text(today_of(parsed));
        case "fits":
            return fits_text(w[0]);
        case "affected":
            return affected_text(w[0], parsed.values.get("--bed", ""));
        case "chat":
            start_chat();
            return "";
        case _:
            raise BadCommandLine(f"unknown command '{cmd.name}'");
    }
}

impl run_cli(argv: list[str]) -> int {
    if len(argv) == 0 {
        print(main_help(), file=sys.stderr);
        return WRONG_COMMAND_LINE;
    }
    first = argv[0];
    if first in ["--help", "-h", "help"] {
        if first == "help" and len(argv) > 1 {
            asked = find_command(argv[1]);
            if asked is None {
                print(f"plotkeeper: unknown command '{argv[1]}'", file=sys.stderr);
                return WRONG_COMMAND_LINE;
            }
            print(command_help(asked));
            return OK;
        }
        print(main_help());
        return OK;
    }
    cmd = find_command(first);
    if cmd is None {
        print(f"plotkeeper: unknown command '{first}' (see plotkeeper --help)", file=sys.stderr);
        return WRONG_COMMAND_LINE;
    }
    rest = argv[1:];
    if "--help" in rest or "-h" in rest {
        print(command_help(cmd));
        return OK;
    }
    try {
        parsed = parse(cmd, rest);
        load_garden();
        out = perform(cmd, parsed);
        if out != "" {
            print(out);
        }
        return OK;
    } except UnknownName as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        return WRONG_NAME;
    } except Conflict as e {
        print(f"plotkeeper: not planted: {e}", file=sys.stderr);
        print("Run it again with --force to plant anyway.", file=sys.stderr);
        return WRONG_COMMAND_LINE;
    } except (BadCommandLine, BadRequest) as e {
        print(f"plotkeeper: {e}", file=sys.stderr);
        print(f"Usage: plotkeeper {cmd.name} {cmd.args}".rstrip(), file=sys.stderr);
        return WRONG_COMMAND_LINE;
    }
}
