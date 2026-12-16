impl parser -> argparse.ArgumentParser {
    raw = argparse.RawDescriptionHelpFormatter;
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts and keep track of what you spend.",
        epilog=("Receipts are kept in receiptbox.json in the current folder.\n\n"
            "exit status:\n"
            "  0  it worked\n"
            "  1  a wrong name or file\n"
            "  2  a wrong command line\n"
            "  3  the model can't be used\n\n"
            "Run `receiptbox COMMAND --help` for what a command does."),
        formatter_class=raw,
    );
    commands = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    add = commands.add_parser(
        "add",
        help="read receipt photos and keep them",
        description=("Read each PHOTO of a shop receipt with the model and keep its shop, its date "
            "and every line: the thing bought, how many, the price, and a category (food, "
            "household, drink or other)."),
        epilog=("A photo is a PNG or JPEG of 2 MB at most; any other file is refused before "
            "anything is\n"
            "sent to the model. A photo kept already is not read again.\n\n"
            "The model is OpenAI's gpt-5.4-mini, with the key in OPENAI_API_KEY. Settings:\n"
            "  JAC_LLM_MODEL    another model, such as gpt-5.4\n"
            "  JAC_LLM_ADDRESS  an OpenAI-compatible server to use in place of OpenAI's,\n"
            "                   such as http://localhost:11434/v1 for a local one\n\n"
            "examples:\n"
            "  receiptbox add receipt.png\n"
            "  receiptbox add photos/*.jpg"),
        formatter_class=raw,
    );
    add.add_argument(
        "photos", metavar="PHOTO", nargs="+", help="a photo of a receipt, PNG or JPEG"
    );
    commands.add_parser(
        "ask",
        help="chat about your spending",
        description=("Start a chat about what you spent: ask in your own words, and the model "
            "answers from the receipts kept, as it writes. It only reads them: it never adds, "
            "changes or deletes anything. The chat is remembered until it ends."),
        epilog=("questions to try:\n"
            "  how much did I spend on drinks in May?\n"
            "  where is milk cheapest?\n\n"
            "An empty line, `quit` or Ctrl-D ends the chat. Questions may also be piped in, one a "
            "line.\n"
            "The model is chosen as for `receiptbox add` (see `receiptbox add --help`)."),
        formatter_class=raw,
    );
    shops = commands.add_parser(
        "shops",
        help="list the shops, with how many receipts and how much was spent at each",
        description="List every shop, with how many receipts and how much was spent at each.",
    );
    receipts = commands.add_parser(
        "receipts",
        help="list the receipts, oldest first",
        description="List every receipt, oldest first: its number, date, shop, items and total.",
    );
    spent = commands.add_parser(
        "spent",
        help="how much was spent, in all or by shop or category",
        description="Add up what was spent, on every receipt or on those of one month.",
        epilog="examples:\n  receiptbox spent\n  receiptbox spent --month 2026-05 --by category",
        formatter_class=raw,
    );
    spent.add_argument(
        "--month", metavar="YYYY-MM", default="", help="only receipts of this month"
    );
    spent.add_argument(
        "--by",
        dest="group",
        choices=["shop", "category"],
        default="",
        help="split the sum by shop or by category",
    );
    where_ = commands.add_parser(
        "where",
        help="where a thing was bought, with the lowest and highest price paid",
        description="List every shop THING was bought at, with the lowest and highest price paid "
            "for one.",
        epilog="THING may be part of a name: `receiptbox where milk` finds \"Milk 1L\".",
    );
    where_.add_argument("thing", metavar="THING", nargs="+", help="the thing, or part of its name");
    delete = commands.add_parser(
        "delete",
        help="remove a receipt",
        description=("Remove the receipt numbered RECEIPT and its lines. A shop or a thing that no "
            "other receipt mentions is removed with it; nothing else is."),
    );
    delete.add_argument(
        "number",
        metavar="RECEIPT",
        type=int,
        help="the receipt's number, as `receiptbox receipts` shows it",
    );
    return p;
}

impl run(argv: list[str]) -> int {
    p = parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
    command: str = args.command or "";
    if not command {
        p.print_help();
        return WRONG_LINE;
    }
    if command == "spent" and args.month and not month_ok(str(args.month)) {
        print(
            f"receiptbox spent: error: --month must be a month written YYYY-MM, such as 2026-05, "
            f"not '{args.month}'",
            file=sys.stderr,
        );
        return WRONG_LINE;
    }
    try {
        load();
        if command == "add" {
            return add_photos([str(x) for x in args.photos]);
        } elif command == "ask" {
            return talk();
        } elif command == "shops" {
            return show_shops();
        } elif command == "receipts" {
            return show_receipts();
        } elif command == "spent" {
            return show_spent(str(args.month), str(args.group));
        } elif command == "where" {
            return show_where(" ".join(args.thing));
        } elif command == "delete" {
            return remove(int(args.number));
        }
    } except BadFile as e {
        return fail(str(e), WRONG_NAME);
    } except NotFound as e {
        return fail(str(e), WRONG_NAME);
    } except KeyboardInterrupt {
        print();
        return OK;
    } except Exception as e {
        return fail(f"{type(e).__name__}: {e}", WRONG_NAME);
    }
    return fail(f"unknown command '{command}'", WRONG_LINE);
}

impl fail(message: str, status: int) -> int {
    print(f"receiptbox: {message}", file=sys.stderr);
    return status;
}

impl table(headers: list[str], rows: list[list[str]], right: list[int]) -> str {
    widths = [len(h) for h in headers];
    for row in rows {
        for (i, cell) in enumerate(row) {
            widths[i] = max(widths[i], len(cell));
        }
    }
    def line(cells: list[str]) -> str {
        parts: list[str] = [];
        for (i, cell) in enumerate(cells) {
            parts.append(cell.rjust(widths[i]) if i in right else cell.ljust(widths[i]));
        }
        return "  ".join(parts).rstrip();
    }
    out = [line(headers)];
    out.extend([line(row) for row in rows]);
    return "\n".join(out);
}

impl qty_text(qty: float) -> str {
    if qty == int(qty) {
        return str(int(qty));
    }
    return f"{qty:g}";
}

impl show_shops -> int {
    rows = shop_rows();
    if not rows {
        print("No shops yet. Add a receipt with `receiptbox add PHOTO`.");
        return OK;
    }
    print(
        table(
            ["SHOP", "RECEIPTS", "SPENT"],
            [[r.name, str(r.receipts), money(r.spent)] for r in rows],
            [1, 2],
        ),
    );
    return OK;
}

impl show_receipts -> int {
    rows = receipt_rows();
    if not rows {
        print("No receipts yet. Add one with `receiptbox add PHOTO`.");
        return OK;
    }
    print(
        table(
            ["#", "DATE", "SHOP", "ITEMS", "TOTAL"],
            [[str(r.number), r.date or "?", r.shop, str(r.items), money(r.total)] for r in rows],
            [0, 3, 4],
        ),
    );
    return OK;
}

impl show_spent(month: str, group: str) -> int {
    rows = spent_rows(month=month, group=group);
    total = sum([r.amount for r in rows]);
    span = f" in {month}" if month else "";
    if not rows {
        print(f"Nothing spent{span}.");
        return OK;
    }
    if group {
        print(
            table(
                [group.upper(), "SPENT"],
                [[r.label, money(r.amount)] for r in rows] + [["total", money(total)]],
                [1],
            ),
        );
    } else {
        print(f"Spent{span}: {money(total)}");
    }
    return OK;
}

impl show_where(thing: str) -> int {
    rows = price_rows(thing);
    names: list[str] = [];
    for r in rows {
        if r.thing not in names {
            names.append(r.thing);
        }
    }
    for (i, name) in enumerate(names) {
        if i > 0 {
            print();
        }
        print(name);
        mine = [r for r in rows if r.thing == name];
        print(
            table(
                ["  SHOP", "LOWEST", "HIGHEST", "BOUGHT"],
                [["  " + r.shop, money(r.lowest), money(r.highest), f"{r.times}x"] for r in mine],
                [1, 2, 3],
            ),
        );
    }
    return OK;
}

impl remove(number: int) -> int {
    r = find_receipt(number);
    label = f"receipt {number} ({shop_of(r).name}, {r.date or 'no date'}, {money(total_of(r))})";
    gone = delete_receipt(number);
    save();
    print(f"Removed {label}.");
    for g in gone {
        print(f"  no other receipt mentions {g}: removed it too");
    }
    return OK;
}

impl add_photos(paths: list[str]) -> int {
    photos: list[Photo] = [];
    refused: list[str] = [];
    for path in paths {
        try {
            photos.append(photo_of(path));
        } except BadPhoto as e {
            refused.append(str(e));
        }
    }
    if refused {
        for message in refused {
            print(f"receiptbox: {message}", file=sys.stderr);
        }
        print("receiptbox: nothing was read: add the photos again without these", file=sys.stderr);
        return WRONG_NAME;
    }
    status = OK;
    for photo in photos {
        kept = receipt_with(photo.digest);
        if kept is not None {
            print(f"{photo.path}: kept already, as receipt {kept.number}");
            continue;
        }
        print(f"Reading {photo.path} ...", flush=True);
        try {
            read = read_receipt(photo);
        } except ModelUnusable as e {
            return fail(str(e), NO_MODEL);
        }
        bought = bought_of(read);
        if not bought {
            print(
                f"receiptbox: {photo.path}: no lines could be read: is it a shop receipt?",
                file=sys.stderr,
            );
            status = WRONG_NAME;
            continue;
        }
        r = add_receipt(
            read.shop.strip() or "Unknown shop",
            clean_date(read.date),
            bought,
            photo=photo.name,
            digest=photo.digest,
        );
        save();
        total = total_of(r);
        print(f"Receipt {r.number}: {shop_of(r).name}, {r.date or 'no date'}, {money(total)}");
        print(
            table(
                ["  QTY", "THING", "EACH", "PRICE", "CATEGORY"],
                [
                    [
                        "  " + qty_text(b.qty),
                        b.thing,
                        money(b.price),
                        money(b.amount),
                        b.category.name.lower(),
                    ]
                    for b in bought
                ],
                [0, 2, 3],
            ),
        );
        printed = cents_of(read.total);
        if printed > 0 and printed != total {
            print(
                f"  note: the lines add up to {money(total)}, but the receipt's total is "
                f"{money(printed)}",
            );
        }
    }
    return status;
}

impl prompts -> Iterator[str] {
    forever {
        try {
            yield input("you> ");
        } except EOFError {
            print();
            return;
        }
    }
}

impl talk -> int {
    interactive = sys.stdin.isatty();
    if interactive {
        print("Ask about your spending. An empty line, `quit` or Ctrl-D ends the chat.\n");
        return chat(prompts(), interactive=True);
    }
    return chat(piped(), interactive=False);
}

impl piped -> Iterator[str] {
    for line in sys.stdin {
        yield str(line);
    }
}
