impl month_arg(text: str) -> str {
    try {
        return check_month(text);
    } except ValueError as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}

impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description="Read photos of shop receipts and keep track of what you spend. Receipts are "
            "kept in receiptbox.json in the current folder.",
        epilog="Exit status: 0 when it worked, 1 for a wrong name or file, 2 for a wrong command "
            "line, 3 when the model cannot be used. `receiptbox COMMAND --help` explains a "
            "command. The model is OpenAI's, with the key in OPENAI_API_KEY; JAC_LLM_MODEL names "
            "another model, and JAC_LLM_ADDRESS a local OpenAI-compatible server to use in its "
            "place.",
    );
    commands = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    commands.add_parser(
        "ask",
        help="chat with the assistant about your spending",
        description="Start a chat about your spending, such as `how much did I spend on drinks in "
            "May?` or `where is milk cheapest?`. The assistant reads the kept receipts and never "
            "changes them. It remembers the conversation until the chat ends, and prints each "
            "answer as it is written. An empty line, `quit` or Ctrl-D ends the chat.",
    );
    add = commands.add_parser(
        "add",
        help="read receipt photos with the model and keep them",
        description="Read each PHOTO with the model and keep its shop, date and lines, each thing "
            "with a category (food, household, drink, other). A photo must be a PNG or JPEG of 2 "
            "MB at most: every photo is checked before any is sent to the model. A receipt already "
            "kept is not kept twice.",
    );
    add.add_argument(
        "photos", nargs="+", metavar="PHOTO", help="a photo of a receipt, PNG or JPEG"
    );
    shops = commands.add_parser(
        "shops",
        help="list the shops, with how many receipts and how much was spent at each",
        description="List every shop a kept receipt is from, with how many receipts and how much "
            "was spent there, most first.",
    );
    receipts = commands.add_parser(
        "receipts",
        help="list the kept receipts",
        description="List the kept receipts, oldest first: each one's number, date, shop, lines "
            "and total. The number is what `receiptbox delete` takes.",
    );
    receipts.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only the receipts of this month",
    );
    receipts.add_argument(
        "--lines",
        action="store_true",
        help="show every line of each receipt: the thing, its category, how many, the price",
    );
    spent = commands.add_parser(
        "spent",
        help="how much was spent, in all or in a month, split by shop or category",
        description="Say how much was spent, in all or in one month, and split it by shop or by "
            "category when asked.",
    );
    spent.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only what was spent in this month, such as 2026-05",
    );
    spent.add_argument(
        "--by",
        dest="per",
        choices=["shop", "category"],
        default="",
        help="split the total by shop or by category",
    );
    where = commands.add_parser(
        "where",
        help="every shop a thing was bought at, with the lowest and highest price paid",
        description="Say every shop THING was bought at, with how often and the lowest and highest "
            "price paid for one. THING is matched without regard to capitals: `milk` finds Milk 1L "
            "when no thing is called just milk.",
    );
    where.add_argument(
        "thing", nargs="+", metavar="THING", help="the thing, as on the receipt or a word of it"
    );
    delete = commands.add_parser(
        "delete",
        help="remove a receipt and its lines",
        description="Remove a receipt and its lines. A shop or a thing that no other receipt "
            "mentions goes with it; nothing else changes.",
    );
    delete.add_argument(
        "receipt",
        type=int,
        metavar="RECEIPT",
        help="the receipt's number, as `receiptbox receipts` shows it",
    );
    return p;
}

impl data_path -> str {
    return os.path.join(os.getcwd(), DATA_FILE);
}

impl fail(message: str, status: int) -> int {
    print(f"receiptbox: {message}", file=sys.stderr);
    return status;
}

impl run(argv: list[str]) -> int {
    p = make_parser();
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else 0;
    }
    try {
        load(data_path());
        return do_command(args);
    } except ModelTrouble as e {
        return fail(f"the model cannot be used: {e}", 3);
    } except BadPhoto as e {
        return fail(str(e), 1);
    } except NotFound as e {
        return fail(str(e), 1);
    } except BadData as e {
        return fail(str(e), 1);
    } except OSError as e {
        return fail(str(e), 1);
    } except KeyboardInterrupt {
        return fail("stopped", 130);
    }
}

impl do_command(args: argparse.Namespace) -> int {
    command: str = args.command;
    if command == "ask" {
        return chat();
    } elif command == "add" {
        photos: list[str] = args.photos;
        return do_add(photos);
    } elif command == "shops" {
        print(shops_text());
    } elif command == "receipts" {
        print(receipts_text(args.month or "", args.lines));
    } elif command == "spent" {
        print(spent_text(args.month or "", args.per));
    } elif command == "where" {
        words: list[str] = args.thing;
        print(where_text(" ".join(words)));
    } elif command == "delete" {
        gone = delete_receipt(args.receipt);
        save(data_path());
        said = f"Deleted receipt {gone.number}";
        if gone.shops {
            said += f"; no receipt is left from {', '.join(gone.shops)}, so it is gone too";
        }
        if gone.things {
            said += f"; gone with it: {', '.join(gone.things)}";
        }
        print(said + ".");
    }
    return 0;
}

impl do_add(photos: list[str]) -> int {
    scans = [(path, open_photo(path)) for path in photos];
    showing = sys.stderr.isatty();
    status = 0;
    for (path, scan) in scans {
        if showing {
            print(f"reading {path} ...", end="", file=sys.stderr, flush=True);
        }
        try {
            got = read_receipt(scan, path);
            kept = same_receipt(got);
            made = add_receipt(got, path) if kept is None else None;
        } except BadPhoto as e {
            if showing {
                print("\r\x1b[K", end="", file=sys.stderr, flush=True);
            }
            fail(str(e), 1);
            status = 1;
            continue;
        } except BadData as e {
            raise ModelTrouble(f"the model's reply does not fit a receipt ({e})");
        } finally {
            if showing {
                print("\r\x1b[K", end="", file=sys.stderr, flush=True);
            }
        }
        if kept is not None {
            print(f"{path}: already kept as receipt {kept.number}, so not kept again");
            continue;
        }
        if made is None {
            continue;
        }
        save(data_path());
        count = len(lines_of(made));
        print(
            f"{path}: receipt {made.number}, {shop_of(made).name}, {made.date}, {count} "
            f"{'line' if count == 1 else 'lines'}, {money(total_of(made))}",
        );
    }
    return status;
}
