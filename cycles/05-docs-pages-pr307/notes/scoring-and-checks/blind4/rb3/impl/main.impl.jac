impl month_arg(text: str) -> str {
    if not re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", text) {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not a month written YYYY-MM, such as 2026-05"
        );
    }
    return text;
}

impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description=ABOUT,
        epilog=EXITS,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    cmds = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    add = cmds.add_parser(
        "add",
        help="read receipt photos and keep them",
        description="Read one or more receipt photos (PNG or JPEG, 2 MB at most) with the model, "
            "and keep each one's shop, date and lines. Each thing bought gets a category: food, "
            "household, drink or other.",
        epilog=EXITS,
    );
    add.add_argument("photos", nargs="+", metavar="PHOTO", help="a PNG or JPEG photo of a receipt");
    cmds.add_parser(
        "shops",
        help="list the shops, with what was spent at each",
        description="List every shop a kept receipt is from, with its receipts and what was spent "
            "there.",
        epilog=EXITS,
    );
    rec = cmds.add_parser(
        "receipts",
        help="list the receipts",
        description="List the kept receipts, oldest first: number, date, shop, lines and total.",
        epilog=EXITS,
    );
    rec.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only that month's receipts",
    );
    show = cmds.add_parser(
        "show",
        help="show one receipt's lines",
        description="Show one receipt: every thing bought on it, how many, the price and its "
            "category.",
        epilog=EXITS,
    );
    show.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as `receiptbox receipts` lists it"
    );
    spent = cmds.add_parser(
        "spent",
        help="say what was spent",
        description="Say what was spent, in all or in one month, in all or by shop or by category.",
        epilog=EXITS,
    );
    spent.add_argument(
        "--month", type=month_arg, default=None, metavar="YYYY-MM", help="only that month"
    );
    spent.add_argument(
        "--by",
        choices=["shop", "category"],
        default=None,
        help="split the total by shop or by category",
    );
    where = cmds.add_parser(
        "where",
        help="where a thing was bought, and its lowest and highest price",
        description="List every shop THING was bought at, with the lowest and highest price paid "
            "for one. THING is matched without regard to case, and a part of a name finds every "
            "thing whose name holds it.",
        epilog=EXITS,
    );
    where.add_argument(
        "thing", nargs="+", metavar="THING", help="the thing bought, as the receipt names it"
    );
    delete = cmds.add_parser(
        "delete",
        help="delete a receipt",
        description="Delete a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes too; nothing else does.",
        epilog=EXITS,
    );
    delete.add_argument(
        "receipt", metavar="RECEIPT", help="the receipt's number, as `receiptbox receipts` lists it"
    );
    cmds.add_parser(
        "ask",
        help="chat with the assistant about your spending",
        description="Start a chat about your spending: \"how much did I spend on drinks in May?\", "
            "\"where is milk cheapest?\". The assistant reads the receipts and never changes them. "
            "It remembers the chat until it ends: type exit, or press Ctrl-D.",
        epilog=EXITS,
    );
    return p;
}

impl say(lines: list[str]) {
    for line in lines {
        print(line);
    }
}

impl complain(message: str) {
    print(f"receiptbox: {message}", file=sys.stderr);
}

impl dispatch(args: argparse.Namespace) -> int {
    command: str = args.command;
    path = data_path();
    load(path);
    if command == "add" {
        photos = [check_photo(str(given)) for given in args.photos];
        check_key();
        for photo in photos {
            print(f"Reading {photo.path} ...", flush=True);
            lines = add_photo(photo);
            save(path);
            say(lines);
        }
    } elif command == "shops" {
        say(show_shops());
    } elif command == "receipts" {
        say(show_receipts(str(args.month or "")));
    } elif command == "show" {
        say(show_receipt(receipt_num(str(args.receipt))));
    } elif command == "spent" {
        say(show_spent(str(args.month or ""), str(args.by or "")));
    } elif command == "where" {
        say(show_where(" ".join(args.thing)));
    } elif command == "delete" {
        lines = do_delete(receipt_num(str(args.receipt)));
        save(path);
        say(lines);
    } elif command == "ask" {
        check_key();
        print("Ask about your spending. Type exit, or press Ctrl-D, to end the chat.");
        chat(typed_lines(), show_text);
    }
    return 0;
}

impl run(argv: list[str]) -> int {
    args = make_parser().parse_args(argv);
    try {
        return dispatch(args);
    } except Refused as e {
        complain(str(e));
        return 1;
    } except ModelTrouble as e {
        complain(str(e));
        return 3;
    } except KeyboardInterrupt {
        print();
        return 130;
    } except OSError as e {
        complain(f"{e.strerror or e}: {e.filename or ''}");
        return 1;
    }
}

impl typed_lines -> Iterator[str] {
    while True {
        try {
            line = input("\nyou> ");
        } except EOFError {
            print();
            return;
        }
        yield line;
    }
}

impl show_text(text: str) {
    print(text, end="", flush=True);
}
