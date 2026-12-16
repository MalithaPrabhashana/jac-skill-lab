impl Args.has_flag(flag: str) -> bool {
    return flag in self.flags;
}

impl Args.value(option: str) -> str | None {
    return self.values.get(option);
}

impl specs -> list[Spec] {
    return [
        Spec(
            name="init",
            usage="planboard init PROJECT --start DATE [--force]",
            summary="start an empty plan",
            details="Writes a new, empty plan for PROJECT whose work starts on DATE (YYYY-MM-DD).\n"
                "If DATE is not a working day, work starts on the next one.\n"
                "Refuses to replace a plan that exists unless --force is given.",
            positionals=["PROJECT"],
            options={"--start": True, "--force": False},
        ),
        Spec(
            name="add",
            usage="planboard add KIND NAME [--estimate DAYS] [--approver PERSON]",
            summary="add a person, team, task, approval, milestone or holiday",
            details="KIND is one of:\n"
                "  person NAME                       someone who does work\n"
                "  team NAME                         a group of people\n"
                "  task NAME --estimate DAYS         work that takes DAYS working days (1 or "
                "more)\n"
                "  approval NAME --approver PERSON   a sign-off: always 1 working day, exactly one "
                "approver\n"
                "  milestone NAME                    takes no time, nobody assigned; done when all "
                "it waits for is done\n"
                "  holiday DATE                      a day (YYYY-MM-DD) that is not a working day\n"
                "Names of items, people and teams must each be unique.",
            positionals=["KIND", "NAME"],
            options={"--estimate": True, "--approver": True},
        ),
        Spec(
            name="join",
            usage="planboard join PERSON TEAM",
            summary="put a person in a team",
            details="Adds PERSON to TEAM. A person can be in several teams.",
            positionals=["PERSON", "TEAM"],
        ),
        Spec(
            name="leave",
            usage="planboard leave PERSON TEAM",
            summary="take a person out of a team",
            details="Removes PERSON from TEAM.",
            positionals=["PERSON", "TEAM"],
        ),
        Spec(
            name="assign",
            usage="planboard assign ITEM PERSON (--lead | --helper | --approver)",
            summary="put a person on an item",
            details="--lead      PERSON leads the task (a task has one lead at most)\n"
                "--helper    PERSON helps on the task (any number of helpers)\n"
                "--approver  PERSON becomes the approver of the approval, replacing the one it "
                "had\n"
                "A milestone has nobody assigned.",
            positionals=["ITEM", "PERSON"],
            options={"--lead": False, "--helper": False, "--approver": False},
        ),
        Spec(
            name="unassign",
            usage="planboard unassign ITEM PERSON",
            summary="take a person off a task",
            details="Removes PERSON as lead or helper of the task ITEM.\n"
                "An approval always keeps one approver: use 'assign --approver' to change it.",
            positionals=["ITEM", "PERSON"],
        ),
        Spec(
            name="wait",
            usage="planboard wait ITEM ON [--gap DAYS] [--reason TEXT]",
            summary="say that ITEM waits for ON",
            details="ITEM cannot start until ON is done, and then DAYS more working days (default "
                "0).\n"
                "TEXT says why, for example \"needs 2 days to cure\".\n"
                "Refused when it would make a loop; the loop is named.\n"
                "Saying it again for the same pair updates the gap and the reason.",
            positionals=["ITEM", "ON"],
            options={"--gap": True, "--reason": True},
        ),
        Spec(
            name="unwait",
            usage="planboard unwait ITEM ON",
            summary="remove the wait of ITEM for ON",
            details="ITEM no longer waits for ON.",
            positionals=["ITEM", "ON"],
        ),
        Spec(
            name="done",
            usage="planboard done ITEM",
            summary="mark a task or an approval as done",
            details="Marks ITEM done. A milestone cannot be marked by hand: it is done as soon as\n"
                "everything it waits for is done.",
            positionals=["ITEM"],
        ),
        Spec(
            name="list",
            usage="planboard list [items | people | teams | holidays]",
            summary="list items (the default), people, teams or holidays",
            details="One per line, by name.",
            positionals=["WHAT"],
            optional=1,
        ),
        Spec(
            name="show",
            usage="planboard show [item | person | team] NAME",
            summary="show everything known about an item, a person or a team",
            details="show NAME, or show item NAME: its kind, status, who is on it, what it waits "
                "for\n"
                "  directly and what waits for it directly, each with gap and reason.\n"
                "show person NAME: their teams, and their open items with their role on each.\n"
                "show team NAME: its members, and how many open items each one leads.",
            positionals=["KIND", "NAME"],
            optional=1,
        ),
        Spec(
            name="blocked-by",
            usage="planboard blocked-by ITEM",
            summary="everything that has to finish before ITEM can start",
            details="Every item ITEM waits for, directly or not, nearest first, each once, with "
                "how\n"
                "many steps away it is and whether it is done.",
            positionals=["ITEM"],
        ),
        Spec(
            name="impact",
            usage="planboard impact ITEM",
            summary="everything that moves if ITEM slips",
            details="Every item that waits for ITEM, directly or not, nearest first, each once, "
                "with\n"
                "how many steps away it is.",
            positionals=["ITEM"],
        ),
        Spec(
            name="ready",
            usage="planboard ready",
            summary="open items that could start today",
            details="Open tasks and approvals whose every wait is done. Milestones are left out:\n"
                "they take no time and are done when what they wait for is done.",
        ),
        Spec(
            name="unowned",
            usage="planboard unowned ITEM",
            summary="the nearest open item ITEM waits on that has no lead",
            details="Searches what ITEM waits for, nearest first, and stops at the first open "
                "task\n"
                "with no lead (or approval with no approver). Milestones never have a lead and "
                "are\n"
                "passed over.",
            positionals=["ITEM"],
        ),
        Spec(
            name="schedule",
            usage="planboard schedule [--if ITEM+N]",
            summary="earliest start and finish of every open item, and the project finish",
            details="Working days are Monday to Friday, minus the plan's holidays. Items start at\n"
                "the project start date, after everything they wait for and its gap.\n"
                "Items marked * are on the longest chain: they have no room to slip.\n"
                "--if ITEM+N  schedule as if ITEM took N more working days, and say how far the\n"
                "             project finish moves.",
            options={"--if": True},
        ),
        Spec(
            name="check",
            usage="planboard check",
            summary="report every problem in a plan file edited by hand",
            details="Reports loops, approvals with no approver or with an estimate, milestones "
                "with\n"
                "people, names that do not exist, and anything else the file gets wrong.\n"
                "Exit status 1 when there is any problem.",
        ),
    ];
}

impl spec_named(called: str) -> Spec | None {
    for s in specs() {
        if s.name == called {
            return s;
        }
    }
    return None;
}

impl parse_args(argv: list[str]) -> Args {
    a = Args();
    rest: list[str] = [];
    i = 0;
    while i < len(argv) {
        token = argv[i];
        if token == "--" {
            rest.extend(argv[i:]);
            break;
        }
        if token == "-h" or token == "--help" {
            a.help = True;
        } elif token == "--file" {
            if i + 1 >= len(argv) {
                raise UsageError("--file needs a path");
            }
            a.file = argv[i + 1];
            i += 1;
        } elif token.startswith("--file=") {
            a.file = token[7:];
        } else {
            rest.append(token);
        }
        i += 1;
    }
    if not a.file {
        raise UsageError("--file needs a path");
    }
    if not rest {
        return a;
    }
    if rest[0].startswith("-") and rest[0] != "--" {
        raise UsageError(f"unknown option '{rest[0]}'");
    }
    a.command = rest[0];
    found = spec_named(a.command);
    if found is None {
        raise UsageError(f"unknown command '{a.command}'");
    }
    if a.help {
        return a;
    }
    spec: Spec = found;
    only_positionals = False;
    j = 1;
    while j < len(rest) {
        token = rest[j];
        if only_positionals or not token.startswith("-") or token == "-" {
            a.positionals.append(token);
        } elif token == "--" {
            only_positionals = True;
        } else {
            option = token;
            given: str | None = None;
            if "=" in token {
                (option, _, given) = token.partition("=");
            }
            if option not in spec.options {
                raise UsageError(f"'{spec.name}' has no option '{option}'");
            }
            if spec.options[option] {
                if given is None {
                    if j + 1 >= len(rest) {
                        raise UsageError(f"{option} needs a value");
                    }
                    given = rest[j + 1];
                    j += 1;
                }
                a.values[option] = given;
            } else {
                if given is not None {
                    raise UsageError(f"{option} takes no value");
                }
                if option not in a.flags {
                    a.flags.append(option);
                }
            }
        }
        j += 1;
    }
    most = len(spec.positionals);
    least = most - spec.optional;
    if len(a.positionals) < least {
        missing = spec.positionals[len(a.positionals)];
        raise UsageError(f"'{spec.name}' needs {missing}");
    }
    if len(a.positionals) > most {
        raise UsageError(f"'{spec.name}' got too many arguments: {' '.join(a.positionals[most:])}");
    }
    return a;
}

impl main_help -> str {
    lines = [
        "planboard: keep a project plan and ask it questions from the terminal.",
        "",
        "Usage: planboard [--file PATH] COMMAND [ARGS...]",
        "",
        "Commands:",
    ];
    for s in specs() {
        lines.append(f"  {s.name.ljust(11)} {s.summary}");
    }
    lines.extend([
        "",
        "Options:",
        "  --file PATH  the plan file (default: plan.json in the current folder)",
        "  -h, --help   show help; 'planboard COMMAND --help' explains one command",
        "",
        "Exit status: 0 when it worked, 1 when the plan or a name is wrong,",
        "2 when the command line is wrong.",
    ]);
    return "\n".join(lines);
}

impl command_help(spec: Spec) -> str {
    return f"Usage: {spec.usage}\n\n"
        f"{spec.summary[0].upper()}{spec.summary[1:]}.\n\n"
        f"{spec.details}\n\n"
        f"Every command also takes --file PATH (default: plan.json).";
}
