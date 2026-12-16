impl money(amount: float) -> str {
    return f"{amount:.2f}";
}

impl amount_text(q: float) -> str {
    return str(int(q)) if q == int(q) else f"{q:g}";
}

impl say_error(text: str) {
    print(f"receiptbox: {text}", file=sys.stderr);
}

impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts and keep track of what you spend. Receipts are "
            "kept in receiptbox.json in the current folder.",
        epilog="Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the "
            "model can't be used. 'receiptbox COMMAND --help' explains a command.",
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    ad = cmds.add_parser(
        "add",
        help="read receipt photos and keep them",
        description="Read one or more photos of shop receipts (PNG or JPEG, 2 MB at most each) "
            "with the model, and keep each receipt: its shop, its date and every line, each thing "
            "with a category. Every photo is checked before any is sent; a photo kept already is "
            "not read again.",
        epilog="The model is OpenAI's, with the key in OPENAI_API_KEY. JAC_LLM_MODEL names another "
            "model, and JAC_LLM_ADDRESS a local OpenAI-compatible server to use instead.",
    );
    ad.add_argument("photos", metavar="PHOTO", nargs="+", help="a photo of a receipt");
    cmds.add_parser(
        "ask",
        help="chat with the assistant about your spending",
        description="Chat about your spending, such as 'how much did I spend on drinks in May?' or "
            "'where is milk cheapest?'. The assistant looks things up in the kept receipts and "
            "never changes them. It remembers the chat until it ends: an empty line, 'quit' or "
            "Ctrl-D ends it.",
        epilog="The model is the one 'receiptbox add --help' describes.",
    );
    cmds.add_parser(
        "shops",
        help="list the shops, with what was spent at each",
        description="List every shop a kept receipt is from, with its receipts and what was spent "
            "there.",
    );
    rs = cmds.add_parser(
        "receipts",
        help="list the kept receipts",
        description="List the kept receipts, oldest first: number, date, shop, lines and total.",
    );
    rs.add_argument(
        "--month", metavar="YYYY-MM", type=month_arg, help="only the receipts of this month"
    );
    sh = cmds.add_parser(
        "show",
        help="show one receipt's lines",
        description="Show the lines of one receipt: each thing bought, its category, how many, the "
            "price and the amount.",
    );
    sh.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as 'receiptbox receipts' lists it"
    );
    sp = cmds.add_parser(
        "spent",
        help="what was spent, in all or by shop or category",
        description="Say what was spent, over every receipt or over one month, in all or split by "
            "shop or by category.",
    );
    sp.add_argument(
        "--month", metavar="YYYY-MM", type=month_arg, help="only this month, such as 2026-05"
    );
    sp.add_argument(
        "--by", choices=["shop", "category"], help="split the total by shop or by category"
    );
    wh = cmds.add_parser(
        "where",
        help="where a thing was bought, and the prices paid",
        description="List every shop a thing was bought at, with the lowest and highest price paid "
            "for one. A part of the name finds every thing that has it, as 'milk' finds 'Milk 1L'.",
    );
    wh.add_argument("thing", metavar="THING", nargs="+", help="the thing, or a part of its name");
    de = cmds.add_parser(
        "delete",
        help="delete a receipt",
        description="Delete one receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes with it; nothing else changes.",
    );
    de.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as 'receiptbox receipts' lists it"
    );
    return p;
}

impl month_arg(text: str) -> str {
    t = text.strip();
    if re.fullmatch(r"\d{4}-\d{2}", t) is None or not 1 <= int(t[5:7]) <= 12 {
        raise argparse.ArgumentTypeError(f"a month is YYYY-MM, such as 2026-05, not '{text}'");
    }
    return t;
}

impl receipt_number(text: str) -> int {
    t = text.strip().lstrip("#");
    return int(t) if t.isdigit() else 0;
}

impl show_shops -> int {
    rows = shop_rows();
    if not rows {
        print("No receipts kept yet. Add one with: receiptbox add PHOTO");
        return OK;
    }
    width = max([len(r.name) for r in rows] + [4]);
    print(f"{'Shop':<{width}}  Receipts      Spent");
    for r in rows {
        print(f"{r.name:<{width}}  {r.receipts:>8}  {money(r.spent):>9}");
    }
    return OK;
}

impl show_receipts(month: str) -> int {
    rows = receipt_rows(month);
    if not rows {
        print(
            "No receipts kept for " + month + "."
                if month
                else "No receipts kept yet. Add one with: receiptbox add PHOTO",
        );
        return OK;
    }
    width = max([len(r.shop) for r in rows] + [4]);
    print(f"{'#':>4}  {'Date':<10}  {'Shop':<{width}}  Lines      Total");
    for r in rows {
        print(
            f"{r.number:>4}  {r.date or '?':<10}  {r.shop:<{width}}  {r.lines:>5}  "
            f"{money(r.total):>9}",
        );
    }
    return OK;
}

impl show_receipt(text: str) -> int {
    number = receipt_number(text);
    found = [r for r in receipt_rows() if r.number == number];
    if not found {
        say_error(f"no receipt {text}: 'receiptbox receipts' lists them");
        return WRONG_NAME;
    }
    print_receipt(number);
    return OK;
}

impl print_receipt(number: int) {
    r = [r for r in receipt_rows() if r.number == number][0];
    print(f"Receipt {r.number}: {r.shop}, {r.date or 'no date'}");
    lines = receipt_lines(number);
    width = max([len(ln.thing) for ln in lines] + [5]);
    for ln in lines {
        print(
            f"  {ln.thing:<{width}}  {ln.category:<9}  {amount_text(ln.quantity):>4} x "
            f"{money(ln.unit_price):>7}  {money(ln.amount):>9}",
        );
    }
    print(f"  {'Total':<{width}}  {'':<9}  {'':>4}   {'':>7}  {money(r.total):>9}");
}

impl add_photos(paths: list[str]) -> int {
    photos: list[Photo] = [];
    refused = False;
    for path in paths {
        try {
            photos.append(load_photo(path));
        } except PhotoError as e {
            say_error(str(e));
            refused = True;
        }
    }
    if refused {
        say_error("nothing was read: every photo must be a PNG or JPEG of 2 MB at most");
        return WRONG_NAME;
    }
    fresh: list[Photo] = [];
    for photo in photos {
        kept = receipt_with_digest(photo.digest);
        if kept != 0 or photo.digest in [f.digest for f in fresh] {
            print(
                f"{photo.path}: kept already as receipt {kept}, not read again"
                    if kept
                    else f"{photo.path}: given twice, read once",
            );
        } else {
            fresh.append(photo);
        }
    }
    if not fresh {
        return OK;
    }
    problem = model_problem();
    if problem != "" {
        say_error(f"the model can't be used: {problem}");
        return NO_MODEL;
    }
    status = OK;
    for photo in fresh {
        try {
            draft = read_receipt(photo.image);
        } except (ByError, CodecError) as e {
            if photo_refused(e) {
                say_error(
                    f"{photo.path}: the model could not open this photo, which may be damaged; "
                    f"nothing was kept",
                );
                status = WRONG_NAME;
                continue;
            }
            say_error(f"the model can't be used: {trouble(e)}");
            return NO_MODEL;
        }
        if not draft.is_receipt or not [d for d in draft.lines if d.thing.strip() != ""] {
            say_error(f"{photo.path}: this does not look like a shop receipt, so nothing was kept");
            status = WRONG_NAME;
            continue;
        }
        r = keep_draft(draft, os.path.basename(photo.path), photo.digest);
        save_book();
        print(f"{photo.path}:");
        print_receipt(r.number);
    }
    return status;
}

impl show_spent(month: str, grouping: str) -> int {
    s = spending(month, grouping);
    where = f" in {month}" if month else "";
    count = f"{s.receipts} receipt" + ("" if s.receipts == 1 else "s");
    print(f"Spent {money(s.total)}{where}, on {count}.");
    if s.groups {
        width = max([len(g.label) for g in s.groups] + [5]);
        for g in s.groups {
            print(f"  {g.label:<{width}}  {money(g.spent):>9}");
        }
    }
    return OK;
}

impl show_where(name: str) -> int {
    found = prices_of(name);
    if not found {
        say_error(
            f"nothing called '{name}' was bought: 'receiptbox receipts' and 'receiptbox show' list "
            f"what was",
        );
        return WRONG_NAME;
    }
    for tp in found {
        print(f"{tp.thing} ({tp.category})");
        width = max([len(p.shop) for p in tp.shops] + [4]);
        for p in tp.shops {
            times = f"{p.times} receipt" + ("" if p.times == 1 else "s");
            print(
                f"  {p.shop:<{width}}  lowest {money(p.lowest):>7}  highest {money(p.highest):>7}  "
                f"({times})",
            );
        }
    }
    return OK;
}

impl delete_receipt(text: str) -> int {
    number = receipt_number(text);
    found = [r for r in receipt_rows() if r.number == number];
    if not found or not drop_receipt(number) {
        say_error(f"no receipt {text}: 'receiptbox receipts' lists them");
        return WRONG_NAME;
    }
    save_book();
    r = found[0];
    print(f"Deleted receipt {r.number}: {r.shop}, {r.date or 'no date'}, {money(r.total)}.");
    return OK;
}

impl run(argv: list[str]) -> int {
    p = build_parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else OK;
    }
    command: str = args.command;
    month: str | None = getattr(args, "month", None);
    try {
        open_book();
    } except BookError as e {
        say_error(str(e));
        return WRONG_NAME;
    }
    try {
        if command == "ask" {
            return chat();
        } elif command == "add" {
            return add_photos(args.photos);
        } elif command == "shops" {
            return show_shops();
        } elif command == "receipts" {
            return show_receipts(month or "");
        } elif command == "show" {
            return show_receipt(args.receipt);
        } elif command == "spent" {
            grouping: str = args.by or "";
            return show_spent(month or "", grouping);
        } elif command == "where" {
            return show_where(" ".join(args.thing));
        } elif command == "delete" {
            return delete_receipt(args.receipt);
        }
    } except OSError as e {
        say_error(f"{BOOK_FILE} can't be written: {e}");
        return WRONG_NAME;
    }
    return WRONG_USE;
}

impl chat -> int {
    problem = model_problem();
    if problem != "" {
        say_error(f"the model can't be used: {problem}");
        return NO_MODEL;
    }
    print("Ask about your spending. An empty line, 'quit' or Ctrl-D ends the chat.");
    history: list[Message] = [];
    forever {
        try {
            question = input("> ").strip();
        } except (EOFError, KeyboardInterrupt) {
            print();
            return OK;
        }
        if question == "" or question.lower() in ["quit", "exit", "bye"] {
            return OK;
        }
        try {
            ended_line = True;
            for event in answer(question, history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                    ended_line = event.text.endswith("\n");
                }
            }
            if not ended_line {
                print();
            }
        } except (ByError, CodecError) as e {
            print();
            say_error(f"the model can't be used: {trouble(e)}");
            return NO_MODEL;
        } except KeyboardInterrupt {
            print();
            return OK;
        }
    }
    return OK;
}
