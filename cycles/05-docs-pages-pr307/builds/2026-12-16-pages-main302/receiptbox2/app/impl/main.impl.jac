impl month_arg(text: str) -> str {
    if not is_month(text) {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a month: write it as YYYY-MM, such as 2026-05"
        );
    }
    return text;
}

impl number_arg(text: str) -> int {
    t = text.strip().lstrip("#");
    if not t.isdigit() or int(t) == 0 {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a receipt number: `receiptbox receipts` lists them"
        );
    }
    return int(t);
}

impl amount(v: float) -> str {
    return f"{v:.2f}";
}

impl qty(q: float) -> str {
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

impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts and track what you spend. Receipts are kept in "
            "receiptbox.json in the current folder.",
        epilog="Run `receiptbox COMMAND --help` for what a command takes.\n\n"
            "Exit status: 0 when it worked, 1 for a wrong name or file, 2 for a wrong command "
            "line, 3 when the model cannot be used.\n\n"
            "The model: OpenAI's API by default, with the key in OPENAI_API_KEY. JAC_LLM_MODEL "
            "names another model (default gpt-5.4-mini); JAC_LLM_ADDRESS sends the requests to a "
            "local OpenAI-compatible server instead, such as http://localhost:11434/v1, which "
            "needs no key.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    commands = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    add = commands.add_parser(
        "add",
        help="read receipt photos and keep them",
        description="Read one or more receipt photos (PNG or JPEG, 2 MB at most) with the model, "
            "and keep each receipt: its shop, its date and every line, with a category for each "
            "thing bought.",
    );
    add.add_argument("photos", nargs="+", metavar="PHOTO", help="a photo of a receipt");
    commands.add_parser(
        "shops",
        help="list the shops",
        description="List every shop, with how many receipts are kept from it and what was spent "
            "there.",
    );
    commands.add_parser(
        "receipts",
        help="list the receipts",
        description="List every receipt, oldest first, with its number.",
    );
    spent = commands.add_parser(
        "spent",
        help="show what was spent",
        description="Show what was spent in all, or in one month, and optionally split by shop or "
            "by category.",
    );
    spent.add_argument(
        "--month", type=month_arg, default=None, metavar="YYYY-MM", help="only this month"
    );
    spent.add_argument(
        "--by",
        dest="split",
        choices=["shop", "category"],
        default="",
        help="split the total by shop or by category",
    );
    where = commands.add_parser(
        "where",
        help="show where a thing was bought",
        description="Show every shop a thing was bought at, with the lowest and highest price paid "
            "for one.",
    );
    where.add_argument(
        "thing",
        nargs="+",
        metavar="THING",
        help="the thing's name as read from the receipt, such as Milk 1L (case does not matter)",
    );
    delete = commands.add_parser(
        "delete",
        help="delete a receipt",
        description="Delete a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes too.",
    );
    delete.add_argument("receipt", type=number_arg, metavar="RECEIPT", help="the receipt's number");
    commands.add_parser(
        "ask",
        help="chat with the assistant about spending",
        description="Ask questions about your spending in a chat. The assistant only reads the "
            "receipts; it never changes them. End the chat with an empty line, `exit`, or Ctrl-D.",
    );
    return p;
}

impl show_shops {
    rows = shop_rows();
    if not rows {
        print("No shops yet: `receiptbox add PHOTO` reads a receipt.");
        return;
    }
    table(
        [["SHOP", "RECEIPTS", "SPENT"]] + [
            [r.name, str(r.receipts), amount(r.spent)]
            for r in rows
        ],
        [1, 2],
    );
}

impl show_receipts {
    rows = receipt_rows();
    if not rows {
        print("No receipts yet: `receiptbox add PHOTO` reads one.");
        return;
    }
    table(
        [["#", "DATE", "SHOP", "LINES", "TOTAL"]] + [
            [str(r.number), r.date, r.shop, str(r.lines), amount(r.total)]
            for r in rows
        ],
        [0, 3, 4],
    );
}

impl show_spent(month: str, split: str) {
    s = spending(month, split);
    when = f" in {month}" if month else "";
    print(f"Spent{when}: {amount(s.total)}");
    if s.rows {
        table([["  " + r.name, amount(r.spent)] for r in s.rows], [1]);
    }
}

impl show_where(thing: str) {
    try {
        p = prices_of(thing);
    } except NotFound as e {
        like = things_like(thing);
        if like {
            raise NotFound(
                f"no thing named '{thing}' was bought; did you mean: {', '.join(like)}?"
            );
        }
        raise e;
    }
    print(f"{p.thing} ({p.category})");
    table(
        [["  SHOP", "LOWEST", "HIGHEST", "TIMES"]] + [
            ["  " + r.shop, amount(r.lowest), amount(r.highest), str(r.times)]
            for r in p.shops
        ],
        [1, 2, 3],
    );
}

impl show_delete(number: int, path: str) {
    gone = delete_receipt(number);
    save_box(path);
    print(
        f"Deleted receipt #{gone.number}: {gone.shop}, {gone.date}, {gone.lines} lines, "
        f"{amount(gone.total)}.",
    );
}

impl show_add(photos: list[str], path: str) {
    files = [check_photo(p) for p in photos];
    model_ready();
    for (i, photo) in enumerate(files) {
        print(f"Reading {photos[i]} ...", flush=True);
        r = add_read(read_photo(photo), os.path.basename(photos[i]));
        save_box(path);
        row = receipt_row(r);
        print(f"Kept receipt #{row.number}: {row.shop}, {row.date}, {amount(row.total)}");
        table(
            [
                [
                    "  " + l.thing,
                    l.category,
                    qty(l.quantity) + " x " + amount(l.price),
                    amount(l.amount),
                ]
                for l in line_rows(row.number)
            ],
            [3],
        );
    }
}

impl show_ask {
    model_ready();
    start_chat();
    print("Ask about your spending. An empty line, `exit` or Ctrl-D ends the chat.");
    while True {
        try {
            said = input("> ").strip();
        } except EOFError {
            print();
            break;
        }
        if said == "" or said.lower() in ["exit", "quit", "bye"] {
            break;
        }
        try {
            for piece in reply(said) {
                print(piece, end="", flush=True);
            }
        } finally {
            print(flush=True);
        }
    }
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else 0;
    }
    path = os.path.join(os.getcwd(), BOX_FILE);
    command: str = args.command;
    try {
        load_box(path);
        if command == "shops" {
            show_shops();
        } elif command == "receipts" {
            show_receipts();
        } elif command == "spent" {
            show_spent(args.month or "", args.split or "");
        } elif command == "where" {
            show_where(" ".join(args.thing));
        } elif command == "delete" {
            show_delete(args.receipt, path);
        } elif command == "add" {
            show_add(args.photos, path);
        } elif command == "ask" {
            show_ask();
        }
    } except ModelFailed as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return 3;
    } except (NotFound, BadBox, PhotoRefused) as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return 1;
    } except OSError as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return 1;
    } except KeyboardInterrupt {
        print(file=sys.stderr);
        return 130;
    }
    return 0;
}
