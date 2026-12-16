impl month_arg(text: str) -> str {
    if re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", text) is None {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a month: write it as YYYY-MM, such as 2026-05"
        );
    }
    return text;
}

impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts and track what you spend. Everything is kept in "
            "receiptbox.db in the current folder.",
        epilog="Run `receiptbox COMMAND --help` for what a command takes. Exit status: 0 it "
            "worked, 1 a wrong name or file, 2 a wrong command line, 3 the model cannot be used.",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    a = sub.add_parser(
        "add",
        help="read receipt photos with the model and keep them",
        description="Read one or more photos of shop receipts with the model, and keep for each "
            "its shop, its date and every line: the thing bought, how many, the price of one, and "
            "a category (food, household, drink or other) the model chooses. A photo must be a PNG "
            "or a JPEG of 2 MB at most; one that is not is refused before anything is sent to the "
            "model. A photo kept before is not read again. The model is OpenAI's, with the key in "
            "OPENAI_API_KEY, unless `receiptbox config` says otherwise.",
    );
    a.add_argument("photos", nargs="+", metavar="PHOTO", help="a photo of a receipt (PNG or JPEG)");
    sub.add_parser(
        "shops",
        help="list the shops, with how many receipts and how much was spent at each",
        description="List every shop a kept receipt is from, with its receipts and the money spent "
            "there.",
    );
    r = sub.add_parser(
        "receipts",
        help="list the kept receipts",
        description="List every kept receipt: its number, date, shop, lines and total.",
    );
    r.add_argument(
        "--month", type=month_arg, default=None, help="only receipts of this month (YYYY-MM)"
    );
    s = sub.add_parser(
        "show",
        help="show one receipt line by line",
        description="Show one receipt: each thing bought, its category, how many, the price and "
            "the line's total.",
    );
    s.add_argument(
        "receipt",
        type=int,
        metavar="RECEIPT",
        help="the receipt's number, as `receiptbox receipts` lists it",
    );
    sp = sub.add_parser(
        "spent",
        help="how much was spent, in all or in a month, by shop or by category",
        description="Show how much was spent: in all, or in one month, and split by shop or by "
            "category.",
    );
    sp.add_argument("--month", type=month_arg, default=None, help="only this month (YYYY-MM)");
    sp.add_argument(
        "--by",
        dest="per",
        choices=["shop", "category"],
        default="",
        help="split the total by shop or by category",
    );
    w = sub.add_parser(
        "where",
        help="every shop a thing was bought at, with the lowest and highest price paid",
        description="Show every shop THING was bought at, with the lowest and highest price paid "
            "for one. THING is matched without regard to case, and by a part of its name when no "
            "name is exactly it.",
    );
    w.add_argument("thing", metavar="THING", help="the thing bought, such as milk");
    d = sub.add_parser(
        "delete",
        help="remove a receipt and its lines",
        description="Remove a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes too; nothing else changes.",
    );
    d.add_argument(
        "receipt",
        type=int,
        metavar="RECEIPT",
        help="the receipt's number, as `receiptbox receipts` lists it",
    );
    q = sub.add_parser(
        "ask",
        help="chat with an assistant about your spending",
        description="Chat with an assistant about your spending, such as \"how much did I spend on "
            "drinks in May?\" or \"where is milk cheapest?\". It looks things up in the kept "
            "receipts and never changes them. Its answers are printed as they are written, and it "
            "remembers the conversation until the chat ends: on an empty line with Ctrl-D, or with "
            "exit. Given a QUESTION, it answers that one and ends.",
    );
    q.add_argument(
        "question", nargs="*", metavar="QUESTION", help="one question to answer, in place of a chat"
    );
    c = sub.add_parser(
        "config",
        help="show or change a setting: the model, or a local OpenAI-compatible server",
        description="Show or change a setting, kept in receiptbox.db. `model` is the model asked "
            "(OpenAI's gpt-5.4-mini unless set); `server` is the address of a local "
            "OpenAI-compatible server, such as http://localhost:11434/v1, asked in place of "
            "OpenAI's API. With no KEY every setting is shown; with KEY alone, that one.",
    );
    c.add_argument(
        "key", nargs="?", choices=["model", "server"], metavar="KEY", help="model or server"
    );
    c.add_argument("value", nargs="?", default="", metavar="VALUE", help="the new value");
    c.add_argument("--unset", action="store_true", help="go back to the default");
    return p;
}

impl run(argv: list[str], data: str = DATA_FILE) -> int {
    p = build_parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code is None else int(e.code);
    }
    if args.command is None {
        p.print_help(sys.stderr);
        return 2;
    }
    try {
        book = Book(path=data);
    } except sqlite3.Error as e {
        print(f"receiptbox: can't open {data}: {e}", file=sys.stderr);
        return 1;
    }
    try {
        return dispatch(args, book);
    } except BookError as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return 1;
    } except PhotoError as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return 1;
    } except ModelError as e {
        print(f"receiptbox: {e}", file=sys.stderr);
        return 3;
    } except KeyboardInterrupt {
        print("", file=sys.stderr);
        return 130;
    } except sqlite3.Error as e {
        print(f"receiptbox: {data} can't be read or written: {e}", file=sys.stderr);
        return 1;
    } finally {
        book.close();
    }
}

impl dispatch(args: any, book: Book) -> int {
    command: str = args.command;
    if command == "add" {
        return cmd_add(book, args.photos);
    } elif command == "shops" {
        return cmd_shops(book);
    } elif command == "receipts" {
        return cmd_receipts(book, "" if args.month is None else args.month);
    } elif command == "show" {
        return cmd_show(book, args.receipt);
    } elif command == "spent" {
        return cmd_spent(book, "" if args.month is None else args.month, args.per);
    } elif command == "where" {
        return cmd_where(book, args.thing);
    } elif command == "delete" {
        return cmd_delete(book, args.receipt);
    } elif command == "ask" {
        return cmd_ask(book, " ".join(args.question));
    } elif command == "config" {
        key: str = "" if args.key is None else args.key;
        return cmd_config(book, key, args.value, args.unset);
    }
    return 2;
}

impl table(rows: list[list[str]], right: list[int] = []) {
    if len(rows) == 0 {
        return;
    }
    widths = [max([len(r[i]) for r in rows]) for i in range(len(rows[0]))];
    for row in rows {
        cells: list[str] = [];
        for (i, cell) in enumerate(row) {
            cells.append(cell.rjust(widths[i]) if i in right else cell.ljust(widths[i]));
        }
        print("  ".join(cells).rstrip());
    }
}

impl amount(value: float) -> str {
    return f"{value:.2f}";
}

impl count(value: float) -> str {
    return str(int(value)) if value == int(value) else f"{value:g}";
}

impl cmd_shops(book: Book) -> int {
    shops = book.shops();
    if len(shops) == 0 {
        print("No receipts kept yet: `receiptbox add PHOTO` reads one.");
        return 0;
    }
    rows = [["SHOP", "RECEIPTS", "SPENT"]];
    for s in shops {
        rows.append([s.shop, str(s.receipts), amount(s.spent)]);
    }
    table(rows, [1, 2]);
    return 0;
}

impl cmd_receipts(book: Book, month: str) -> int {
    receipts = book.receipts(month);
    if len(receipts) == 0 {
        print(
            "No receipts kept for " + month + "."
                if month != ""
                else "No receipts kept yet: `receiptbox add PHOTO` reads one.",
        );
        return 0;
    }
    rows = [["RECEIPT", "DATE", "SHOP", "LINES", "TOTAL"]];
    for r in receipts {
        rows.append([str(r.receipt), r.date, r.shop, str(r.lines), amount(r.total)]);
    }
    table(rows, [0, 3, 4]);
    return 0;
}

impl cmd_show(book: Book, id: int) -> int {
    r = book.receipt(id);
    print(f"Receipt {r.receipt}: {r.shop}, {r.date}");
    rows = [["THING", "CATEGORY", "QTY", "PRICE", "TOTAL"]];
    for l in book.lines(id) {
        rows.append([l.thing, l.category, count(l.quantity), amount(l.price), amount(l.total)]);
    }
    rows.append(["Total", "", "", "", amount(r.total)]);
    table(rows, [2, 3, 4]);
    return 0;
}

impl cmd_spent(book: Book, month: str, per: str) -> int {
    s = book.spent(month, per);
    when = f" in {month}" if month != "" else "";
    if per == "" {
        print(f"Spent{when}: {amount(s.total)}");
        return 0;
    }
    if len(s.parts) == 0 {
        print(f"Nothing spent{when}.");
        return 0;
    }
    rows = [[per.upper(), "SPENT"]];
    for part in s.parts {
        rows.append([part.name, amount(part.spent)]);
    }
    rows.append(["Total" + when, amount(s.total)]);
    table(rows, [1]);
    return 0;
}

impl cmd_where(book: Book, thing: str) -> int {
    for (i, b) in enumerate(book.where(thing)) {
        if i > 0 {
            print();
        }
        print(f"{b.thing} ({b.category})");
        rows = [["SHOP", "LOWEST", "HIGHEST", "TIMES"]];
        for p in b.places {
            rows.append([p.shop, amount(p.lowest), amount(p.highest), str(p.times)]);
        }
        table(rows, [1, 2, 3]);
    }
    return 0;
}

impl cmd_delete(book: Book, id: int) -> int {
    gone = book.delete(id);
    print(f"Deleted receipt {gone.receipt}.");
    if len(gone.shops) > 0 {
        print("No other receipt mentions the shop " + ", ".join(gone.shops) + ", so it went too.");
    }
    if len(gone.things) > 0 {
        print("No other receipt mentions " + ", ".join(gone.things) + ", so they went too.");
    }
    return 0;
}

impl cmd_config(book: Book, key: str, value: str, unset: bool) -> int {
    keys = [key] if key != "" else ["model", "server"];
    if key != "" and (value != "" or unset) {
        if unset and value != "" {
            print("receiptbox config: give a VALUE or --unset, not both", file=sys.stderr);
            return 2;
        }
        book.set_setting(key, value);
        print(f"{key} = {value}" if value != "" else f"{key} is unset");
        return 0;
    }
    for k in keys {
        v = book.setting(k);
        print(f"{k} = {v}" if v != "" else f"{k} is unset");
    }
    return 0;
}

impl setup_model(book: Book) {
    use_model(book.setting("model"), book.setting("server"));
    model_ready();
}

impl cmd_add(book: Book, paths: list[str]) -> int {
    photos = [check_photo(path) for path in paths];
    setup_model(book);
    status = 0;
    for photo in photos {
        kept = book.find_photo(photo.digest);
        if kept != 0 {
            print(f"{photo.path}: kept already, as receipt {kept}");
            continue;
        }
        try {
            found = scan(photo);
        } except PhotoError as e {
            print(f"receiptbox: {e}", file=sys.stderr);
            status = 1;
            continue;
        }
        same = book.find_same(found);
        if same != 0 {
            print(f"{photo.path}: the same receipt as receipt {same}, so it is not kept twice");
            continue;
        }
        id = book.add(found);
        r = book.receipt(id);
        print(
            f"{photo.path}: receipt {id}, {r.shop}, {r.date}, {r.lines} lines, {amount(r.total)}"
        );
        for l in book.lines(id) {
            print(f"  {l.thing} ({l.category}): {count(l.quantity)} x {amount(l.price)}");
        }
    }
    return status;
}

impl cmd_ask(book: Book, question: str) -> int {
    setup_model(book);
    desk = Desk(book=Book(path=book.path, readonly=True));
    history: list[Message] = [];
    try {
        if question.strip() != "" {
            answer(desk, question.strip(), history);
            return 0;
        }
        print("Ask about your spending. The chat ends with exit, or Ctrl-D.");
        while True {
            try {
                line = input("you> ");
            } except EOFError {
                print();
                break;
            }
            text = line.strip();
            if text == "" {
                continue;
            }
            if text.lower() in ["exit", "quit", "bye"] {
                break;
            }
            answer(desk, text, history);
        }
    } finally {
        desk.book.close();
    }
    return 0;
}

impl answer(desk: Desk, text: str, history: list[Message]) {
    wrote = False;
    try {
        for event in chat(text, desk, history) {
            if event.kind == ByEventKind.TEXT and event.text != "" {
                sys.stdout.write(event.text);
                sys.stdout.flush();
                wrote = True;
            }
        }
    } except ByError as e {
        if wrote {
            print();
        }
        raise model_error(e);
    }
    print();
}
