impl say_error(message: str) {
    print(f"receiptbox: {message}", file=sys.stderr);
}

impl money(amount: float) -> str {
    return f"{amount:.2f}";
}

impl table(rows: list[list[str]], right: list[int]) {
    if not rows {
        return;
    }
    widths = [max([len(r[i]) for r in rows]) for i in range(len(rows[0]))];
    for r in rows {
        cells: list[str] = [];
        for (i, cell) in enumerate(r) {
            cells.append(cell.rjust(widths[i]) if i in right else cell.ljust(widths[i]));
        }
        print("  ".join(cells).rstrip());
    }
}

impl month_arg(text: str) -> str {
    parts = text.split("-");
    if (
        len(parts) != 2
        or len(parts[0]) != 4
        or len(parts[1]) != 2
        or not parts[0].isdigit()
        or not parts[1].isdigit()
        or not 1 <= int(parts[1]) <= 12
    ) {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a month written YYYY-MM, such as 2026-05"
        );
    }
    return text;
}

impl receipt_number(text: str) -> int {
    digits = text.strip().removeprefix("#");
    if not digits.isdigit() {
        raise Failure(
            message=f"'{text}' is not a receipt number: `receiptbox receipts` lists them",
            status=WRONG_NAME,
        );
    }
    return int(digits);
}

impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description=textwrap.fill(
            width=78,
            text="Read photos of shop receipts and keep track of what you spend. Receipts are kept "
                "in receiptbox.json in the current folder.",
        ),
        epilog=MODEL_HELP
            + "\n\n"
            + "Exit status:\n"
                "  0  it worked\n"
                "  1  a wrong name or file\n"
                "  2  a wrong command line\n"
                "  3  the model cannot be used\n\n"
                "`receiptbox COMMAND --help` explains a command.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    commands = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    add_cmd = commands.add_parser(
        "add",
        help="read receipt photos with the model and keep them",
        description=textwrap.fill(
            width=78,
            text="Read one or more photos of shop receipts with the model, and keep each: its "
                "shop, its date, and every line bought, with how many, the price and a category "
                "(food, household, drink, other). A photo must be a PNG or JPEG of 2 MB at most; "
                "every photo is checked before any is sent to the model.",
        ),
        epilog=MODEL_HELP,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    ask_cmd = commands.add_parser(
        "ask",
        help="chat with the assistant about your spending",
        description=textwrap.fill(
            width=78,
            text="Start a chat about your spending, such as \"how much did I spend on drinks in "
                "May?\" or \"where is milk cheapest?\". The assistant looks the answers up in the "
                "receipts kept and never changes them. It remembers the chat until it ends: type "
                "quit, or press Ctrl-D.",
        ),
        epilog=MODEL_HELP,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    add_cmd.add_argument("photos", nargs="+", metavar="PHOTO", help="a receipt photo, PNG or JPEG");
    shops = commands.add_parser(
        "shops",
        help="list the shops, with how many receipts and how much was spent at each",
        description="List every shop with how many receipts were kept from it and how much was "
            "spent there.",
    );
    receipts = commands.add_parser(
        "receipts",
        help="list the receipts, or the lines of one",
        description="List every receipt, oldest first: its number, date, shop, lines and total. "
            "Given a receipt's number, list what it holds.",
    );
    receipts.add_argument(
        "receipt", nargs="?", metavar="RECEIPT", help="a receipt's number, to show its lines"
    );
    spent_cmd = commands.add_parser(
        "spent",
        help="how much was spent, in all or by shop or category",
        description="Say how much was spent, over every receipt or in one month, in all or split "
            "by shop or by category (food, household, drink, other).",
    );
    spent_cmd.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only this month, such as 2026-05",
    );
    spent_cmd.add_argument(
        "--by",
        dest="group",
        choices=["shop", "category"],
        default="",
        help="split the total by shop or by category",
    );
    where_cmd = commands.add_parser(
        "where",
        help="where a thing was bought, with the lowest and highest price paid",
        description="List every shop a thing was bought at, with the lowest and highest price paid "
            "for one. The name may be part of the thing's name, in any case: `milk` finds `Milk "
            "1L`.",
    );
    where_cmd.add_argument("thing", nargs="+", metavar="THING", help="the thing bought");
    delete_cmd = commands.add_parser(
        "delete",
        help="delete a receipt and its lines",
        description="Delete a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes too.",
    );
    delete_cmd.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as `receiptbox receipts` lists it"
    );
    return p;
}

impl show_shops -> int {
    rows = all_shops();
    if not rows {
        print("No shops yet: `receiptbox add PHOTO` reads a receipt.");
        return OK;
    }
    lines = [["SHOP", "RECEIPTS", "SPENT"]];
    for s in rows {
        lines.append([s.name, str(s.receipts), money(s.spent)]);
    }
    table(lines, [1, 2]);
    return OK;
}

impl show_receipts(text: str | None) -> int {
    if text is not None {
        number = receipt_number(text);
        r = find_receipt(number);
        if r is None {
            raise Failure(
                message=f"there is no receipt #{number}: `receiptbox receipts` lists them",
                status=WRONG_NAME,
            );
        }
        row = row_of(r);
        print(f"#{row.number}  {row.shop}  {row.date}");
        lines = [["THING", "CATEGORY", "QTY", "PRICE", "TOTAL"]];
        for l in lines_bought(receipt=number) {
            lines.append([
                l.thing,
                l.category,
                f"{l.quantity:g}",
                money(l.unit_price),
                money(l.total),
            ]);
        }
        lines.append(["total", "", "", "", money(row.total)]);
        table(lines, [2, 3, 4]);
        return OK;
    }
    rows = all_receipts();
    if not rows {
        print("No receipts yet: `receiptbox add PHOTO` reads one.");
        return OK;
    }
    lines = [["#", "DATE", "SHOP", "LINES", "TOTAL"]];
    for row in rows {
        lines.append([f"#{row.number}", row.date, row.shop, str(row.lines), money(row.total)]);
    }
    table(lines, [3, 4]);
    return OK;
}

impl show_spent(month: str, group: str) -> int {
    rows = spent(month, group);
    total = sum([r.total for r in rows]);
    within = f" in {month}" if month else "";
    if not group {
        print(f"Spent{within}: {money(total)}");
        return OK;
    }
    lines = [[group.upper(), "SPENT"]];
    for r in rows {
        lines.append([r.label, money(r.total)]);
    }
    lines.append([f"total{within}", money(total)]);
    table(lines, [1]);
    return OK;
}

impl show_where(thing: str) -> int {
    found = where(thing);
    if not found {
        raise Failure(
            message=f"nothing called '{thing}' was bought: `receiptbox receipts` lists what was",
            status=WRONG_NAME,
        );
    }
    for (i, t) in enumerate(found) {
        if i > 0 {
            print();
        }
        print(f"{t.thing} ({t.category})");
        lines = [["  SHOP", "LOWEST", "HIGHEST", "TIMES"]];
        for p in t.places {
            lines.append([f"  {p.shop}", money(p.lowest), money(p.highest), str(p.times)]);
        }
        table(lines, [1, 2, 3]);
    }
    return OK;
}

impl delete(text: str) -> int {
    number = receipt_number(text);
    row = delete_receipt(number);
    if row is None {
        raise Failure(
            message=f"there is no receipt #{number}: `receiptbox receipts` lists them",
            status=WRONG_NAME,
        );
    }
    save(DATA_FILE);
    print(
        f"Deleted receipt #{row.number}: {row.shop}, {row.date}, {row.lines} lines, "
        f"{money(row.total)}",
    );
    return OK;
}

impl dispatch(args: argparse.Namespace) -> int {
    command: str = args.command;
    if command == "add" {
        return add(args.photos);
    } elif command == "ask" {
        return chat();
    } elif command == "shops" {
        return show_shops();
    } elif command == "receipts" {
        return show_receipts(args.receipt);
    } elif command == "spent" {
        return show_spent(args.month or "", args.group);
    } elif command == "where" {
        return show_where(" ".join(args.thing));
    } elif command == "delete" {
        return delete(args.receipt);
    }
    return WRONG_COMMAND;
}

impl run(argv: list[str]) -> int {
    parser = make_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return OK if e.code is None else int(e.code);
    }
    try {
        load(DATA_FILE);
        return dispatch(args);
    } except Failure as f {
        say_error(f.message);
        return f.status;
    } except StoreError as e {
        say_error(str(e));
        return WRONG_NAME;
    } except (ByError, CodecError) as e {
        say_error(model_problem(e));
        return NO_MODEL;
    }
}

impl model_settings -> ModelSettings {
    settings = ModelSettings(
        name=os.environ.get("JAC_LLM_MODEL", ""), address=os.environ.get("JAC_LLM_ADDRESS", "")
    );
    if os.path.exists(SETTINGS_FILE) {
        cfg = configparser.ConfigParser();
        try {
            cfg.read(SETTINGS_FILE, encoding="utf-8");
        } except configparser.Error as e {
            raise Failure(message=f"{SETTINGS_FILE} can't be read: {e}", status=WRONG_NAME);
        }
        if not settings.name {
            settings.name = cfg.get("model", "name", fallback="").strip();
        }
        if not settings.address {
            settings.address = cfg.get("model", "address", fallback="").strip();
        }
    }
    return settings;
}

impl prepare_model -> ModelSettings {
    settings = model_settings();
    if settings.address {
        os.environ["JAC_LLM_ADDRESS"] = settings.address;
    } elif not os.environ.get("OPENAI_API_KEY") and not os.environ.get("JAC_LLM_KEY") {
        raise Failure(
            message="no key: OPENAI_API_KEY is not set, so the model can't be asked (see "
                "`receiptbox --help`)",
            status=NO_MODEL,
        );
    }
    use_model(settings.name);
    return settings;
}

impl model_problem(e: Exception) -> str {
    text = str(e);
    first = text.split("\n")[0];
    if isinstance(e, CodecError) or "doesn't fit" in text {
        return f"a reply that does not fit: the model's answer was not a receipt Receiptbox can "
            f"keep ({first[:160]})";
    }
    if "can't be reached" in text {
        reason = first.split("can't be reached:", 1)[-1].strip();
        return f"no network: the model's API can't be reached ({reason})";
    }
    if "isn't set" in text {
        return f"no key: {first}";
    }
    if "answered" in text {
        status = text.split("answered", 1)[1].strip().split(":", 1)[0].strip();
        detail = api_message(text);
        if status in ["401", "403"] {
            return f"wrong key: the model's API refused the key ({status}: {detail})";
        }
        return f"the model's API refused the request ({status}: {detail})";
    }
    if "declined" in text {
        return "the model declined to read it";
    }
    return f"the model can't be used: {first[:200]}";
}

impl api_message(text: str) -> str {
    body = text.split(":", 1)[-1].strip() if ":" in text else text;
    try {
        data: dict[str, any] = json.loads(body);
        err = data.get("error");
        if isinstance(err, dict) and err.get("message") {
            return " ".join(str(err["message"]).split())[:200];
        }
        if isinstance(err, str) {
            return " ".join(err.split())[:200];
        }
    } except (ValueError, TypeError) {}
    return " ".join(body.split())[:200];
}

impl add(paths: list[str]) -> int {
    photos: list[Photo] = [];
    for path in paths {
        try {
            photos.append(check_photo(path));
        } except PhotoError as e {
            raise Failure(message=e.message, status=WRONG_NAME);
        }
    }
    prepare_model();
    status = OK;
    for photo in photos {
        try {
            got = read_photo(photo);
        } except PhotoError as e {
            say_error(e.message);
            status = WRONG_NAME;
            continue;
        }
        lines = [
            NewLine(
                thing=l.thing,
                quantity=l.quantity,
                unit_price=l.unit_price,
                total=l.total,
                category=l.category.name.lower(),
            )
            for l in got.lines
        ];
        r = add_receipt(got.shop, got.date, lines, photo.path);
        save(DATA_FILE);
        row = row_of(r);
        print(
            f"#{row.number}  {row.shop}  {row.date}  {row.lines} lines  {money(row.total)}  "
            f"({os.path.basename(photo.path)})",
        );
        rows: list[list[str]] = [];
        for l in lines_bought(receipt=row.number) {
            rows.append([
                f"    {l.thing}",
                f"{l.quantity:g} x {money(l.unit_price)}",
                money(l.total),
                l.category,
            ]);
        }
        table(rows, [1, 2]);
    }
    return status;
}

impl questions -> Iterator[str] {
    while True {
        try {
            yield input("> " if sys.stdin.isatty() else "");
        } except EOFError {
            if sys.stdin.isatty() {
                print();
            }
            return;
        }
    }
}

impl write_now(text: str) {
    print(text, end="", flush=True);
}

impl chat -> int {
    settings = prepare_model();
    use_chat_model(settings.name);
    today = date.today().isoformat();
    if sys.stdin.isatty() {
        print("Ask about your spending. Type quit, or press Ctrl-D, to end the chat.");
    }
    try {
        converse(
            questions(),
            lambda (q: str, h: list[Message]) -> Iterator[ByEvent] { answer(q, today, h) },
            write_now,
        );
    } except KeyboardInterrupt {
        print();
    }
    return OK;
}
