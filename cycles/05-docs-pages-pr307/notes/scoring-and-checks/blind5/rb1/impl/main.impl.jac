impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts with an AI model, keep them in this folder, and "
            "see what you spend.",
        epilog="Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the "
            "model could not be used.",
    );
    commands = p.add_subparsers(dest="command", metavar="COMMAND");
    add = commands.add_parser(
        "add",
        help="read receipt photos and keep them",
        description="Read one or more receipt photos (PNG or JPEG, at most 2 MB each) with the "
            "model, and keep each receipt: its shop, its date, and every line with its category.",
    );
    add.add_argument("photos", nargs="+", metavar="PHOTO", help="a PNG or JPEG photo of a receipt");
    commands.add_parser(
        "shops",
        help="list the shops, with receipts and spending",
        description="List every shop with how many receipts it has and what was spent there.",
    );
    rec = commands.add_parser(
        "receipts",
        help="list the receipts",
        description="List the receipts kept, oldest first, with their number, date, shop, lines "
            "and total.",
    );
    rec.add_argument("--month", metavar="YYYY-MM", default="", help="only receipts of this month");
    sp = commands.add_parser(
        "spent",
        help="show what was spent",
        description="Show the total spent, for all time or one month, optionally broken down by "
            "shop or by category.",
    );
    sp.add_argument("--month", metavar="YYYY-MM", default="", help="only this month");
    sp.add_argument(
        "--by", dest="group", choices=["shop", "category"], default="", help="break the total down"
    );
    wh = commands.add_parser(
        "where",
        help="where a thing was bought, cheapest first",
        description="List every shop a thing was bought at, with the lowest and highest price paid "
            "for one.",
    );
    wh.add_argument("thing", metavar="THING", help="the thing, such as milk");
    de = commands.add_parser(
        "delete",
        help="delete a receipt",
        description="Delete a receipt and its lines. A shop or a thing no other receipt mentions "
            "goes too.",
    );
    de.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as `receipts` shows it"
    );
    commands.add_parser(
        "ask",
        help="chat with the assistant about your spending",
        description="Start a chat about your spending. The assistant only reads what is kept; it "
            "never changes anything. End the chat with an empty line, `quit` or Ctrl-D.",
    );
    return p;
}

impl fail(message: str, status: int) -> int {
    print(f"receiptbox: {message}", file=sys.stderr);
    return status;
}

impl amount(x: float) -> str {
    return f"{x:.2f}";
}

impl quantity(q: float) -> str {
    if q == int(q) {
        return str(int(q));
    }
    return f"{q:g}";
}

impl run(argv: list[str]) -> int {
    p = make_parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else EXIT_OK;
    }
    command: str | None = args.command;
    if command is None {
        p.print_help(file=sys.stderr);
        return EXIT_USAGE;
    }
    month = "";
    if command in ["receipts", "spent"] {
        month = str(args.month);
        if month and not re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", month) {
            print(p.format_usage(), end="", file=sys.stderr);
            return fail(f"--month must be YYYY-MM, such as 2026-05, not '{month}'", EXIT_USAGE);
        }
    }
    try {
        load_box();
    } except (ValueError, KeyError, TypeError) as e {
        return fail(f"{DATA_FILE} in this folder can't be read: {e}", EXIT_NOT_FOUND);
    }
    if command == "add" {
        return do_add([str(x) for x in args.photos]);
    } elif command == "shops" {
        return show_shops();
    } elif command == "receipts" {
        return show_receipts(month);
    } elif command == "spent" {
        return show_spent(month, str(args.group));
    } elif command == "where" {
        return show_where(str(args.thing));
    } elif command == "delete" {
        return do_delete(str(args.receipt));
    } elif command == "ask" {
        try {
            run_chat(input);
        } except ModelUnusable as e {
            return fail(str(e), EXIT_MODEL);
        }
        return EXIT_OK;
    }
    return fail(f"'{command}' is not ready yet", EXIT_USAGE);
}

impl show_shops -> int {
    rows = shops_list();
    if not rows {
        print("No receipts yet: add some with `receiptbox add PHOTO`.");
        return EXIT_OK;
    }
    width = max([len(r.name) for r in rows]);
    for r in rows {
        noun = "receipt" if r.receipts == 1 else "receipts";
        print(f"{r.name:<{width}}  {r.receipts:>3} {noun:<8}  {amount(r.spent):>9}");
    }
    return EXIT_OK;
}

impl show_receipts(month: str) -> int {
    rows = receipts_list(month);
    if not rows {
        print(
            f"No receipts in {month}."
                if month
                else "No receipts yet: add some with `receiptbox add PHOTO`.",
        );
        return EXIT_OK;
    }
    width = max([len(r.shop) for r in rows]);
    print(f"{'#':>4}  {'date':<10}  {'shop':<{width}}  {'lines':>5}  {'total':>9}");
    for r in rows {
        print(
            f"{r.number:>4}  {r.date:<10}  {r.shop:<{width}}  {r.items:>5}  {amount(r.total):>9}"
        );
    }
    return EXIT_OK;
}

impl show_spent(month: str, group: str) -> int {
    s = spending(month, group);
    when = f"in {month}" if month else "in all";
    if s.shares {
        width = max([len(x.name) for x in s.shares] + [5]);
        for x in s.shares {
            print(f"{x.name:<{width}}  {amount(x.spent):>9}");
        }
        print(f"{'total':<{width}}  {amount(s.total):>9}");
    } else {
        print(f"Spent {when}: {amount(s.total)}");
    }
    return EXIT_OK;
}

impl show_where(called: str) -> int {
    found = where_bought(called);
    if not found {
        return fail(
            f"no thing called '{called}' was bought: see `receiptbox receipts`", EXIT_NOT_FOUND
        );
    }
    for w in found {
        print(f"{w.thing}:");
        width = max([len(p.shop) for p in w.shops]);
        for p in w.shops {
            paid = amount(p.lowest)
                if p.lowest == p.highest
                else f"{amount(p.lowest)} to {amount(p.highest)}";
            noun = "time" if p.times == 1 else "times";
            print(f"  {p.shop:<{width}}  {paid:>18}  (bought {p.times} {noun})");
        }
    }
    return EXIT_OK;
}

impl do_delete(num: str) -> int {
    if not num.isdigit() or not delete_receipt(int(num)) {
        return fail(f"there is no receipt {num}: see `receiptbox receipts`", EXIT_NOT_FOUND);
    }
    save_box();
    print(f"Deleted receipt {num}.");
    return EXIT_OK;
}

impl do_add(paths: list[str]) -> int {
    try {
        for path in paths {
            take_photo(path);
        }
    } except PhotoRefused as e {
        return fail(str(e), EXIT_NOT_FOUND);
    }
    for path in paths {
        try {
            got = read_photo(path);
        } except PhotoRefused as e {
            return fail(str(e), EXIT_NOT_FOUND);
        } except ModelUnusable as e {
            return fail(f"can't read {path}: {e}", EXIT_MODEL);
        }
        r = add_receipt(got, photo=os.path.basename(path));
        save_box();
        noun = "line" if len(got.lines) == 1 else "lines";
        print(
            f"Kept receipt {r.number}: {got.shop}, {got.date}, {len(got.lines)} {noun}, "
            f"{amount(receipt_total(r))}",
        );
        for l in got.lines {
            print(
                f"  {l.thing:<24} {quantity(l.qty):>5} x  {amount(l.price):>8}  "
                f"{l.category.name.lower()}",
            );
        }
    }
    return EXIT_OK;
}
