impl month_arg(text: str) -> str {
    if not re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", text) {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a month written YYYY-MM, such as 2026-05"
        );
    }
    return text;
}

impl receipt_arg(text: str) -> int {
    if not re.fullmatch(r"\d+", text) {
        raise argparse.ArgumentTypeError(f"'{text}' is not a receipt number, such as 3");
    }
    return int(text);
}

impl parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts and keep track of what you spend.\n"
            "Receipts are kept in receiptbox.json in the current folder.",
        epilog=EPILOG,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    a = cmds.add_parser(
        "add",
        help="read receipt photos and keep them",
        description="Read one or more receipt photos (PNG or JPEG, 2 MB at most) with the model, "
            "and keep each receipt's shop, date and lines.",
    );
    a.add_argument("photos", nargs="+", metavar="PHOTO", help="a PNG or JPEG photo of a receipt");
    cmds.add_parser(
        "shops",
        help="list the shops, with what was spent at each",
        description="List every shop a kept receipt is from, with its receipts and what was spent "
            "there.",
    );
    r = cmds.add_parser(
        "receipts",
        help="list the kept receipts",
        description="List the kept receipts, oldest first, with their number, date, shop and total.",
    );
    r.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only the receipts of this month",
    );
    s = cmds.add_parser(
        "spent",
        help="say how much was spent",
        description="Say how much was spent in all, or in one month, and optionally split it by "
            "shop or by category.",
    );
    s.add_argument(
        "--month", type=month_arg, default=None, metavar="YYYY-MM", help="only this month"
    );
    s.add_argument(
        "--by",
        choices=["shop", "category"],
        default=None,
        dest="group",
        help="split the total by shop or by category",
    );
    w = cmds.add_parser(
        "where",
        help="say where a thing was bought, and at what price",
        description="List every shop a thing was bought at, with the lowest and highest price paid "
            "for one. A name that matches no thing exactly matches the things whose name contains "
            "it.",
    );
    w.add_argument("thing", nargs="+", metavar="THING", help="the thing, such as milk");
    d = cmds.add_parser(
        "delete",
        help="delete a receipt",
        description="Delete a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes too.",
    );
    d.add_argument(
        "receipt",
        type=receipt_arg,
        metavar="RECEIPT",
        help="the receipt's number, as `receiptbox receipts` shows it",
    );
    cmds.add_parser(
        "ask",
        help="chat with an assistant about your spending",
        description="Start a chat about your spending, such as 'how much did I spend on drinks in "
            "May?'. The assistant only reads the receipts; it never changes them. End the chat "
            "with an empty line, `quit`, or Ctrl-D.",
    );
    return p;
}

impl money(x: float) -> str {
    return f"{x:.2f}";
}

impl count_text(x: float) -> str {
    if x == int(x) {
        return str(int(x));
    }
    return str(x);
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

impl show_shops {
    shops = shop_totals();
    if not shops {
        print("No receipts are kept yet. Add some with `receiptbox add PHOTO`.");
        return;
    }
    rows = [["SHOP", "RECEIPTS", "SPENT"]];
    for s in shops {
        rows.append([s.name, str(s.receipts), money(s.spent)]);
    }
    table(rows, [1, 2]);
}

impl show_receipts(month: str) {
    rs = receipt_summaries(month);
    if not rs {
        print(
            f"No receipts are kept for {month}."
                if month
                else "No receipts are kept yet. Add some with `receiptbox add PHOTO`.",
        );
        return;
    }
    rows = [["#", "DATE", "SHOP", "THINGS", "TOTAL"]];
    for r in rs {
        rows.append([str(r.number), r.date, r.shop, str(r.things), money(r.total)]);
    }
    table(rows, [0, 3, 4]);
}

impl show_spent(month: str, group: str) {
    sp = spending(month, group);
    when = f"in {month}" if month else "in all";
    print(
        f"Spent {when}: {money(sp.total)} on {sp.receipts} receipt{'' if sp.receipts == 1 else 's'}"
    );
    if group and sp.parts {
        rows = [[group.upper(), "SPENT"]];
        for part in sp.parts {
            rows.append([part.name, money(part.amount)]);
        }
        table(rows, [1]);
    }
}

impl show_where(thing: str) -> int {
    found = where_bought(thing);
    if not found {
        print(
            f"receiptbox: no receipt mentions '{thing}'. `receiptbox receipts` lists what is kept.",
            file=sys.stderr,
        );
        return WRONG_NAME;
    }
    rows = [["THING", "SHOP", "LOWEST", "HIGHEST", "TIMES"]];
    for t in found {
        for s in t.shops {
            rows.append([t.thing, s.shop, money(s.lowest), money(s.highest), str(s.times)]);
        }
    }
    table(rows, [2, 3, 4]);
    return 0;
}

impl show_lines(number: int) {
    detail = receipt_detail(number);
    if detail is None {
        return;
    }
    rows = [["  THING", "COUNT", "PRICE", "AMOUNT", "CATEGORY"]];
    for l in detail.lines {
        rows.append([
            "  " + l.thing,
            count_text(l.quantity),
            money(l.unit_price),
            money(l.amount),
            l.category,
        ]);
    }
    table(rows, [1, 2, 3]);
}

impl add_photos(book: Book, paths: list[str]) -> int {
    photos = [check_photo(p) for p in paths];
    ensure_model();
    status = 0;
    for photo in photos {
        kept = receipt_with_digest(photo.digest);
        if kept is not None {
            print(f"{photo.path}: already kept as receipt {kept.number}");
            continue;
        }
        print(f"Reading {photo.path} ...", flush=True);
        read = read_photo(photo);
        if not read.lines {
            print(
                f"receiptbox: {photo.path}: no bought things could be read in it, so it is not kept",
                file=sys.stderr,
            );
            status = WRONG_NAME;
            continue;
        }
        note = "";
        if not read.date {
            read.date = datetime.date.today().isoformat();
            note = " (it prints no date, so today's is kept)";
        }
        r = add_receipt(book, read, photo.path, photo.digest);
        save_book(book);
        s = summary_of(r);
        print(
            f"Kept receipt {s.number}: {s.shop}, {s.date}, {s.things} "
            f"thing{'' if s.things == 1 else 's'}, {money(s.total)}{note}",
        );
        show_lines(s.number);
    }
    return status;
}

impl run(argv: list[str]) -> int {
    try {
        args = parser().parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code == 0 else WRONG_LINE;
    }
    command: str = args.command;
    try {
        book = open_book();
        if command == "add" {
            return add_photos(book, args.photos);
        } elif command == "shops" {
            show_shops();
        } elif command == "receipts" {
            show_receipts(args.month or "");
        } elif command == "spent" {
            show_spent(args.month or "", args.group or "");
        } elif command == "where" {
            return show_where(" ".join(args.thing));
        } elif command == "delete" {
            gone = delete_receipt(book, args.receipt);
            save_book(book);
            print(f"Deleted receipt {gone.number}: {gone.shop}, {gone.date}, {money(gone.total)}");
        } elif command == "ask" {
            ensure_model();
            chat();
        }
    } except KeyboardInterrupt {
        print("\nreceiptbox: stopped", file=sys.stderr);
        return 130;
    } except ModelUnusable as e {
        print(f"receiptbox: the model can't be used: {e}", file=sys.stderr);
        return NO_MODEL;
    } except (NotFound, Unreadable, PhotoRefused) as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return WRONG_NAME;
    } except OSError as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return WRONG_NAME;
    }
    return 0;
}
