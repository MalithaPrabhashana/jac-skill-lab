impl month_arg(text: str) -> str {
    if not re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", text) {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a month written YYYY-MM, such as 2026-05"
        );
    }
    return text;
}

impl qty_text(q: float) -> str {
    if q == int(q) {
        return str(int(q));
    }
    return f"{q:g}";
}

impl table(rows: list[list[str]], right: list[int]) {
    if not rows {
        return;
    }
    widths = [max([len(row[i]) for row in rows]) for i in range(len(rows[0]))];
    for row in rows {
        cells: list[str] = [];
        for (i, cell) in enumerate(row) {
            cells.append(cell.rjust(widths[i]) if i in right else cell.ljust(widths[i]));
        }
        print("  ".join(cells).rstrip());
    }
}

impl parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        description="Read photos of shop receipts with an AI model, keep them in the current\n"
            "folder (receiptbox.json), and see what you spend.",
        epilog="The model:\n"
            "  OPENAI_API_KEY   the key for OpenAI's API, which is used by default\n"
            "  JAC_LLM_MODEL    the model to ask (gpt-5.4-mini when unset)\n"
            "  JAC_LLM_ADDRESS  a local OpenAI-compatible server to use instead, such as\n"
            "                   http://127.0.0.1:11434/v1; it needs no key\n\n"
            "Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line,\n"
            "3 the model could not be used.\n\n"
            "`receiptbox COMMAND --help` explains a command.",
    );
    commands = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    add = commands.add_parser(
        "add",
        help="read receipt photos and keep them",
        description="Read one or more receipt photos (PNG or JPEG, 2 MB at most) with the model "
            "and keep, for each, the shop, the date and every line: the thing bought, how many and "
            "the price, with a category.",
    );
    add.add_argument("photos", nargs="+", metavar="PHOTO", help="a PNG or JPEG photo of a receipt");
    commands.add_parser(
        "shops",
        help="list the shops, with their receipts and what was spent there",
        description="List every shop a kept receipt is from, with how many receipts and what was "
            "spent there.",
    );
    rec = commands.add_parser(
        "receipts",
        help="list the receipts",
        description="List the kept receipts, oldest first, with their number, date, shop and total.",
    );
    rec.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only receipts of that month",
    );
    rec.add_argument("--lines", action="store_true", help="show every line of each receipt");
    sp = commands.add_parser(
        "spent",
        help="what was spent, in all or by shop or category",
        description="Add up what was spent, over every receipt or one month's, in all or grouped "
            "by shop or by category.",
    );
    sp.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only that month, such as 2026-05",
    );
    sp.add_argument(
        "--by",
        choices=["shop", "category"],
        default="",
        dest="group",
        help="group the total by shop or by category",
    );
    wh = commands.add_parser(
        "where",
        help="where a thing was bought, and the lowest and highest price paid",
        description="List every shop a thing was bought at, with the lowest and highest price paid "
            "for one there. The name matches whole (any case), else any thing whose name holds it.",
    );
    wh.add_argument("thing", metavar="THING", help="the thing, such as milk");
    de = commands.add_parser(
        "delete",
        help="remove a receipt and its lines",
        description="Remove a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes too; nothing else does.",
    );
    de.add_argument(
        "receipt",
        type=int,
        metavar="RECEIPT",
        help="the receipt's number, as `receiptbox receipts` lists it",
    );
    commands.add_parser(
        "ask",
        help="chat with an assistant about your spending",
        description="Start a chat about your spending. The assistant only reads what is kept; it "
            "never changes anything. End the chat with `quit` or Ctrl-D.",
    );
    return p;
}

impl show_shops -> int {
    rows = shops();
    if not rows {
        print("No shops yet: `receiptbox add PHOTO` reads a receipt.");
        return 0;
    }
    table(
        [["SHOP", "RECEIPTS", "SPENT"]] + [[s.name, str(s.receipts), money(s.cents)] for s in rows],
        [1, 2],
    );
    return 0;
}

impl show_receipts(month: str, lines: bool) -> int {
    rows = receipts(month);
    if not rows {
        print(
            "No receipts"
                + (f" in {month}." if month else " yet: `receiptbox add PHOTO` reads one."),
        );
        return 0;
    }
    if not lines {
        table(
            [["#", "DATE", "SHOP", "LINES", "TOTAL"]] + [
                [str(r.number), r.date, r.shop, str(len(r.lines)), money(r.cents)]
                for r in rows
            ],
            [0, 3, 4],
        );
        return 0;
    }
    for (i, r) in enumerate(rows) {
        if i > 0 {
            print();
        }
        print(f"#{r.number}  {r.date}  {r.shop}  {money(r.cents)}");
        table(
            [
                [
                    "  " + l.thing,
                    l.category,
                    qty_text(l.qty) + " x " + money(l.unit),
                    money(l.amount),
                ]
                for l in r.lines
            ],
            [2, 3],
        );
    }
    return 0;
}

impl show_spent(month: str, group: str) -> int {
    rows = spent(month, group);
    whole = sum([t.cents for t in rows]);
    span = f" in {month}" if month else "";
    if group == "" {
        print(f"Spent{span}: {money(whole)}");
        return 0;
    }
    if not rows {
        print(f"Nothing spent{span}.");
        return 0;
    }
    table(
        [[group.upper(), "SPENT"]]
            + [[t.key, money(t.cents)] for t in rows]
            + [["total", money(whole)]],
        [1],
    );
    return 0;
}

impl show_where(thing: str) -> int {
    rows = where(thing);
    things = sorted(set([p.thing for p in rows]));
    out: list[list[str]] = [["SHOP", "LOWEST", "HIGHEST", "TIMES"]];
    if len(things) > 1 {
        out = [["THING", "SHOP", "LOWEST", "HIGHEST", "TIMES"]];
    }
    for p in rows {
        row = [p.shop, money(p.lowest), money(p.highest), str(p.times)];
        out.append([p.thing] + row if len(things) > 1 else row);
    }
    if len(things) == 1 {
        print(things[0]);
    }
    table(out, [1, 2, 3] if len(things) == 1 else [2, 3, 4]);
    return 0;
}

impl show_delete(number: int) -> int {
    gone = delete_receipt(number);
    save();
    print(f"Deleted receipt #{gone.number} ({gone.date}, {gone.shop}, {money(gone.cents)}).");
    return 0;
}

impl run(argv: list[str]) -> int {
    try {
        args = parser().parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else 0;
    }
    command: str = args.command;
    try {
        load();
        if command == "ask" {
            return chat();
        } elif command == "add" {
            return show_add(args.photos);
        } elif command == "shops" {
            return show_shops();
        } elif command == "receipts" {
            return show_receipts(args.month or "", args.lines);
        } elif command == "spent" {
            return show_spent(args.month or "", args.group);
        } elif command == "where" {
            return show_where(args.thing);
        } elif command == "delete" {
            return show_delete(args.receipt);
        }
        print(f"receiptbox: {command} is not there yet", file=sys.stderr);
        return WRONG_LINE;
    } except (NotFound, BadData) as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return WRONG_NAME;
    } except ModelProblem as e {
        print(f"receiptbox: the model can't be used: {e}", file=sys.stderr);
        return NO_MODEL;
    } except OSError as e {
        print(f"receiptbox: {e.filename or 'a file'}: {e.strerror or e}", file=sys.stderr);
        return WRONG_NAME;
    } except KeyboardInterrupt {
        print(file=sys.stderr);
        return 130;
    }
}

impl show_add(paths: list[str]) -> int {
    scans: list[tuple[str, File]] = [];
    for path in paths {
        try {
            scans.append((path, photo_file(path)));
        } except PhotoProblem as e {
            print(f"receiptbox: {e}", file=sys.stderr);
        }
    }
    if len(scans) < len(paths) {
        print(
            "receiptbox: nothing was read; give only PNG or JPEG photos of 2 MB at most",
            file=sys.stderr,
        );
        return WRONG_NAME;
    }
    status = 0;
    for (path, scan) in scans {
        live = sys.stderr.isatty();
        if live {
            print(f"{path}: reading...", end="", file=sys.stderr, flush=True);
        }
        try {
            read = read_photo(scan);
        } finally {
            if live {
                print("\r\033[K", end="", file=sys.stderr, flush=True);
            }
        }
        if not read.lines {
            print(f"{path}: no lines of things bought could be read; it is not kept");
            status = WRONG_NAME;
            continue;
        }
        r = add_receipt(read, os.path.basename(path));
        save();
        row = [k for k in receipts() if k.number == r.number][0];
        print(
            f"{path}: kept as #{row.number}  {row.date}  {row.shop}  {len(row.lines)} lines  "
            f"{money(row.cents)}",
        );
    }
    return status;
}
