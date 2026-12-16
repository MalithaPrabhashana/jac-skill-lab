impl say(text: str) {
    print(text, flush=True);
}

impl complain(text: str) {
    print("receiptbox: " + text, file=sys.stderr, flush=True);
}

impl money(x: float) -> str {
    return f"{x:.2f}";
}

impl amount(q: float) -> str {
    if q == int(q) {
        return str(int(q));
    }
    return f"{q:g}";
}

impl table(rows: list[list[str]], right: list[int]) -> list[str] {
    if not rows {
        return [];
    }
    widths = [0] * max([len(r) for r in rows]);
    for r in rows {
        for (i, cell) in enumerate(r) {
            widths[i] = max(widths[i], len(cell));
        }
    }
    out: list[str] = [];
    for r in rows {
        cells: list[str] = [];
        for (i, cell) in enumerate(r) {
            cells.append(cell.rjust(widths[i]) if i in right else cell.ljust(widths[i]));
        }
        out.append("  ".join(cells).rstrip());
    }
    return out;
}

impl receipt_number(text: str) -> int {
    t = text.strip().lstrip("#");
    if not t.isdigit() {
        raise Failed(
            status=WRONG_NAME,
            text=f"no receipt '{text}': a receipt is named by its number, as `receiptbox receipts` "
                f"lists it",
        );
    }
    return int(t);
}

impl open_book -> Book {
    book = Book(path=BOOK_FILE);
    try {
        book.load();
    } except (ValueError, KeyError, TypeError) as e {
        raise Failed(
            status=WRONG_NAME,
            text=f"{BOOK_FILE} in this folder can't be read ({e}): move it aside to start again",
        );
    } except OSError as e {
        raise Failed(status=WRONG_NAME, text=f"{BOOK_FILE} can't be read: {e}");
    }
    return book;
}

impl parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Keep shop receipts read from photos, and see what you spend. Everything is "
            "kept in receiptbox.json in the current folder.",
        epilog="Run `receiptbox COMMAND --help` for what a command does. Exit status: 0 it worked, "
            "1 a wrong name or file, 2 a wrong command line, 3 the model can't be used.",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;
    a = sub.add_parser(
        "add",
        help="read receipt photos with the model and keep them",
        description="Read each PHOTO (PNG or JPEG, at most 2 MB) with the model and keep the "
            "receipt: its shop, its date and every line, each thing with a category. Every photo "
            "is checked before any is sent; a photo kept already is skipped.",
    );
    a.add_argument("photos", metavar="PHOTO", nargs="+", help="a photo of a shop receipt");
    a.set_defaults(handler=cmd_add);
    s = sub.add_parser(
        "shops",
        help="list the shops, with what was spent at each",
        description="List every shop a kept receipt is from, with how many receipts, what was "
            "spent there and the last date.",
    );
    s.set_defaults(handler=cmd_shops);
    r = sub.add_parser(
        "receipts",
        help="list the receipts and their lines",
        description="List the kept receipts, oldest first, each with its number, date, shop, total "
            "and lines.",
    );
    r.add_argument("--month", metavar="YYYY-MM", default="", help="only receipts of this month");
    r.add_argument(
        "--shop", metavar="SHOP", default="", help="only receipts from shops whose name holds SHOP"
    );
    r.add_argument("--short", action="store_true", help="one line per receipt, without its lines");
    r.set_defaults(handler=cmd_receipts);
    sp = sub.add_parser(
        "spent",
        help="what was spent, in all or by shop or category",
        description="Add up what was spent on the kept receipts: in all, or by shop, or by "
            "category (food, household, drink, other).",
    );
    sp.add_argument("--month", metavar="YYYY-MM", default="", help="only receipts of this month");
    sp.add_argument(
        "--by",
        choices=["shop", "category"],
        default="",
        help="split the total by shop or by category",
    );
    sp.set_defaults(handler=cmd_spent);
    w = sub.add_parser(
        "where",
        help="where a thing was bought, lowest and highest price",
        description="Every shop THING was bought at, with the lowest and highest price paid for "
            "one. THING is matched without case; if no thing has that name, every thing whose name "
            "holds it is shown.",
    );
    w.add_argument("thing", metavar="THING", nargs="+", help="the thing bought, such as milk");
    w.set_defaults(handler=cmd_where);
    d = sub.add_parser(
        "delete",
        help="delete a receipt",
        description="Delete RECEIPT and its lines. A shop or a thing that no other receipt "
            "mentions goes too; nothing else changes.",
    );
    d.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as `receiptbox receipts` shows it"
    );
    d.set_defaults(handler=cmd_delete);
    k = sub.add_parser(
        "ask",
        help="chat with the assistant about your spending",
        description="Start a chat about your spending, such as \"how much did I spend on drinks in "
            "May?\" or \"where is milk cheapest?\". The assistant answers from the receipts kept, "
            "through actions that only read: it never changes anything. It remembers the chat "
            "until it ends; an empty line, \"quit\" or Ctrl-D ends it. Given a QUESTION, it "
            "answers that one and ends.",
    );
    k.add_argument(
        "question",
        metavar="QUESTION",
        nargs="*",
        help="a question to answer at once, without a chat",
    );
    k.set_defaults(handler=cmd_ask);
    return p;
}

impl run(argv: list[str]) -> int {
    p = parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        code = e.code;
        if code is None {
            return OK;
        }
        return code if isinstance(code, int) else WRONG_USAGE;
    }
    month: str = getattr(args, "month", "");
    if month and not valid_month(month) {
        complain(f"--month takes a month as YYYY-MM, such as 2026-05, not '{month}'");
        return WRONG_USAGE;
    }
    try {
        return args.handler(args);
    } except Failed as f {
        complain(f.text);
        return f.status;
    } except KeyboardInterrupt {
        return WRONG_NAME;
    } except Exception as e {
        complain(f"{type(e).__name__}: {e}");
        return WRONG_NAME;
    }
}

impl cmd_shops(args: argparse.Namespace) -> int {
    book = open_book();
    rows = book.shops();
    if not rows {
        say("No receipts are kept yet: `receiptbox add PHOTO` reads one.");
        return OK;
    }
    lines = [["SHOP", "RECEIPTS", "SPENT", "LAST"]];
    for s in rows {
        lines.append([s.name, str(s.receipts), money(s.spent), s.last]);
    }
    for l in table(lines, [1, 2]) {
        say(l);
    }
    return OK;
}

impl cmd_receipts(args: argparse.Namespace) -> int {
    book = open_book();
    month: str = args.month;
    shop: str = args.shop;
    rows = book.receipts(month=month, shop=shop);
    if not rows {
        say(
            "No receipts kept"
                + (
                    " for that month or shop."
                        if month or shop
                        else " yet: `receiptbox add PHOTO` reads one."
                ),
        );
        return OK;
    }
    short: bool = args.short;
    head = [["#", "DATE", "SHOP", "LINES", "TOTAL"]];
    for r in rows {
        head.append([str(r.number), r.date, r.shop, str(len(r.lines)), money(r.total)]);
    }
    if short {
        for l in table(head, [0, 3, 4]) {
            say(l);
        }
        return OK;
    }
    first = True;
    for r in rows {
        if not first {
            say("");
        }
        first = False;
        say(f"#{r.number}  {r.date}  {r.shop}  {money(r.total)}");
        for l in line_table(r) {
            say(l);
        }
    }
    return OK;
}

impl cmd_spent(args: argparse.Namespace) -> int {
    book = open_book();
    month: str = args.month;
    by_what: str = args.by;
    rows = book.spent(month=month, by_what=by_what);
    when = f" in {month}" if month else "";
    if not by_what {
        r = rows[0];
        plural = "" if r.receipts == 1 else "s";
        say(f"Spent {money(r.total)}{when} on {r.receipts} receipt{plural}.");
        return OK;
    }
    if not rows {
        say(f"Nothing was spent{when}.");
        return OK;
    }
    lines = [[by_what.upper(), "SPENT", "RECEIPTS"]];
    for s in rows {
        lines.append([s.key, money(s.total), str(s.receipts)]);
    }
    lines.append(["total", money(sum([s.total for s in rows])), ""]);
    for l in table(lines, [1, 2]) {
        say(l);
    }
    return OK;
}

impl cmd_where(args: argparse.Namespace) -> int {
    book = open_book();
    words: list[str] = args.thing;
    thing = " ".join(words);
    rows = book.where(thing);
    if not rows {
        raise Failed(status=WRONG_NAME, text=f"no thing called '{thing}' is on a kept receipt");
    }
    names: list[str] = [];
    for p in rows {
        if p.thing not in names {
            names.append(p.thing);
        }
    }
    for (i, name) in enumerate(names) {
        if i > 0 {
            say("");
        }
        say(name);
        body: list[list[str]] = [];
        for q in rows {
            if q.thing == name {
                times = "once" if q.times == 1 else f"{q.times} times";
                body.append([
                    "   ",
                    q.shop,
                    "lowest",
                    money(q.lowest),
                    "highest",
                    money(q.highest),
                    f"bought {times}, last {q.last}",
                ]);
            }
        }
        for l in table(body, [3, 5]) {
            say(l);
        }
    }
    return OK;
}

impl cmd_delete(args: argparse.Namespace) -> int {
    book = open_book();
    number = receipt_number(args.receipt);
    row = book.receipt(number);
    if row is None {
        raise Failed(
            status=WRONG_NAME, text=f"no receipt #{number}: `receiptbox receipts` lists them"
        );
    }
    book.delete(number);
    book.save();
    say(f"Deleted receipt #{number} ({row.shop}, {row.date}, {money(row.total)}).");
    return OK;
}

impl lines_of(r: Reading) -> list[Line] {
    kept: list[Line] = [];
    for l in r.lines {
        if not l.thing.strip() {
            continue;
        }
        qty = l.qty if l.qty > 0 else 1.0;
        total = l.total or l.each * qty;
        each = l.each or total / qty;
        kept.append(
            Line(
                thing=l.thing.strip(),
                qty=qty,
                each=each,
                total=total,
                category=l.category.name.lower(),
            ),
        );
    }
    return kept;
}

impl cmd_add(args: argparse.Namespace) -> int {
    paths: list[str] = args.photos;
    photos: list[Photo] = [];
    for path in paths {
        try {
            photos.append(check_photo(path));
        } except PhotoError as e {
            raise Failed(status=WRONG_NAME, text=e.text);
        }
    }
    book = open_book();
    if key_missing() {
        raise Failed(status=NO_MODEL, text=trouble(ByError("OPENAI_API_KEY isn't set")));
    }
    status = OK;
    for p in photos {
        old = book.with_digest(p.digest);
        if old is not None {
            say(f"{p.path}: kept already, as receipt #{old.number}; skipped.");
            continue;
        }
        say(f"{p.path}: reading...");
        try {
            reading = read_photo(p);
        } except (ByError, CodecError) as e {
            raise Failed(status=NO_MODEL, text=trouble(e));
        }
        lines = lines_of(reading);
        if not reading.is_receipt or not lines {
            complain(f"{p.path}: the model found no shop receipt in this photo; nothing was kept");
            status = WRONG_NAME;
            continue;
        }
        date = reading.date.strip();
        note = "";
        if not valid_date(date) {
            date = time.strftime("%Y-%m-%d");
            note = " (no date could be read: kept with today's)";
        }
        shop = reading.shop.strip() or "Unknown shop";
        number = book.add(shop, date, lines, p.path, p.digest);
        book.save();
        row = book.receipt(number);
        if row is None {
            continue;
        }
        say(f"#{number}  {date}  {shop}  {len(lines)} lines  {money(row.total)}{note}");
        for l in line_table(row) {
            say(l);
        }
        if reading.total and abs(reading.total - row.total) >= 0.01 {
            say(
                f"     note: the lines add up to {money(row.total)}, the receipt's total says "
                f"{money(reading.total)}",
            );
        }
    }
    return status;
}

impl line_table(r: ReceiptRow) -> list[str] {
    body: list[list[str]] = [];
    for item in r.lines {
        body.append([
            "   ",
            amount(item.qty) + " x",
            item.thing,
            money(item.each),
            money(item.total),
            item.category,
        ]);
    }
    return table(body, [1, 3, 4]);
}

impl ask_one(question: str) -> int {
    debug = bool(os.environ.get("RECEIPTBOX_DEBUG", ""));
    wrote = False;
    try {
        for event in answer(question) {
            if event.kind == ByEventKind.TEXT {
                print(event.text, end="", flush=True);
                wrote = wrote or bool(event.text.strip());
            } elif event.kind == ByEventKind.TOOL_CALL and debug {
                print(f"[{event.tool} {event.args}]", file=sys.stderr, flush=True);
            }
        }
    } except (ByError, CodecError) as e {
        if wrote {
            print();
        }
        raise Failed(status=NO_MODEL, text=trouble(e));
    }
    print(flush=True);
    return OK;
}

impl cmd_ask(args: argparse.Namespace) -> int {
    words: list[str] = args.question;
    open_book();
    if key_missing() {
        raise Failed(status=NO_MODEL, text=trouble(ByError("OPENAI_API_KEY isn't set")));
    }
    if words {
        return ask_one(" ".join(words));
    }
    chatting = sys.stdin.isatty();
    if chatting {
        say("Ask about your spending. An empty line, quit or Ctrl-D ends the chat.");
    }
    while True {
        try {
            question = input("you> " if chatting else "");
        } except EOFError {
            if chatting {
                print();
            }
            return OK;
        }
        question = question.strip();
        if not question or question.lower() in ["quit", "exit", "bye"] {
            return OK;
        }
        if chatting {
            print("receiptbox> ", end="", flush=True);
        }
        ask_one(question);
    }
    return OK;
}
