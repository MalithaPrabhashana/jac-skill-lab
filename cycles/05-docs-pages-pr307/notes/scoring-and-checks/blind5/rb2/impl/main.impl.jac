impl month_arg(text: str) -> str {
    if re.fullmatch(r"[0-9]{4}-(0[1-9]|1[0-2])", text) is None {
        raise argparse.ArgumentTypeError(f"'{text}' is not a month written YYYY-MM");
    }
    return text;
}

impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="receiptbox",
        description=ABOUT,
        epilog=SETTINGS,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    add = sub.add_parser(
        "add",
        help="read receipt photos and keep them",
        description=textwrap.fill(
            "Read one or more receipt photos (PNG or JPEG, at most 2 MB each) with the model, and "
            "keep each receipt: its shop, its date, and every thing bought with how many, the "
            "price and a category (food, household, drink, other). Every photo is checked before "
            "any is sent to the model.",
            79,
        ),
        epilog=SETTINGS,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    add.add_argument(
        "photos", nargs="+", metavar="PHOTO", help="a photo of a receipt, PNG or JPEG"
    );
    sub.add_parser(
        "shops",
        help="list the shops, with what was spent at each",
        description="List every shop a kept receipt is from, with how many receipts and what was "
            "spent there.",
    );
    sub.add_parser(
        "receipts",
        help="list the kept receipts",
        description="List every kept receipt: its number, date, shop, how many lines and its total.",
    );
    spent = sub.add_parser(
        "spent",
        help="say how much was spent",
        description="Say how much was spent in all, or in one month, and optionally split it by "
            "shop or by category.",
    );
    spent.add_argument(
        "--month",
        type=month_arg,
        default=None,
        metavar="YYYY-MM",
        help="only this month, such as 2026-05",
    );
    spent.add_argument(
        "--by",
        dest="group",
        choices=["shop", "category"],
        default="",
        help="split the total by shop or by category",
    );
    where = sub.add_parser(
        "where",
        help="say where a thing was bought, and the prices paid",
        description="List every shop THING was bought at, with the lowest and highest price paid "
            "for one. "
            + "THING is matched without regard to case, and by part of its name when no thing has "
                "that exact name.",
    );
    where.add_argument("thing", nargs="+", metavar="THING", help="the thing, such as milk");
    delete = sub.add_parser(
        "delete",
        help="remove a receipt",
        description="Remove a receipt and its lines. A shop or a thing that no other receipt "
            "mentions is removed too; "
            + "nothing else is.",
    );
    delete.add_argument(
        "receipt",
        type=int,
        metavar="RECEIPT",
        help="the receipt's number, as `receiptbox receipts` lists it",
    );
    sub.add_parser(
        "ask",
        help="chat with an assistant about your spending",
        description=textwrap.fill(
            "Start a chat about your spending, such as \"how much did I spend on drinks in May?\" "
            "or \"where is milk cheapest?\". The assistant only reads what is kept; it never "
            "changes anything. It remembers the conversation until the chat ends: an empty line, "
            "exit, or Ctrl-D ends it.",
            79,
        ),
        epilog=SETTINGS,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    return p;
}

impl shops_text(rows: list[ShopRow]) -> str {
    if not rows {
        return "No shops yet: add a receipt with `receiptbox add PHOTO`.";
    }
    w = max([len(r.name) for r in rows]);
    out: list[str] = [];
    for r in rows {
        n = f"{r.receipts} receipt" + ("" if r.receipts == 1 else "s");
        out.append(f"{r.name.ljust(w)}  {n.ljust(11)} {money(r.spent).rjust(9)}");
    }
    return "\n".join(out);
}

impl receipts_text(rows: list[ReceiptRow]) -> str {
    if not rows {
        return "No receipts yet: add one with `receiptbox add PHOTO`.";
    }
    w = max([len(r.shop) for r in rows] + [4]);
    iw = max([len(str(r.id)) for r in rows] + [1]);
    out: list[str] = [f"{'#'.rjust(iw)}  {'date'.ljust(10)}  {'shop'.ljust(w)}  lines      total"];
    for r in rows {
        out.append(
            f"{str(r.id).rjust(iw)}  {r.date.ljust(10)}  {r.shop.ljust(w)}  "
            f"{str(r.lines).rjust(5)}  {money(r.total).rjust(9)}",
        );
    }
    return "\n".join(out);
}

impl spent_text(rows: list[Total], month: str, group: str) -> str {
    when = f" in {month}" if month else "";
    if group == "" {
        return f"Spent{when}: {money(rows[0].spent)}";
    }
    if not rows {
        return f"Nothing was spent{when}.";
    }
    total = sum([r.spent for r in rows]);
    w = max([len(r.key) for r in rows] + [5]);
    out: list[str] = [f"Spent{when}, by {group}:"];
    for r in rows {
        out.append(f"  {r.key.ljust(w)}  {money(r.spent).rjust(9)}");
    }
    out.append(f"  {'total'.ljust(w)}  {money(total).rjust(9)}");
    return "\n".join(out);
}

impl where_text(found: list[ThingPrices]) -> str {
    out: list[str] = [];
    for t in found {
        out.append(t.thing);
        w = max([len(p.shop) for p in t.shops]);
        for p in t.shops {
            price = money(p.lowest)
                if p.lowest == p.highest
                else f"{money(p.lowest)} to {money(p.highest)}";
            times = f"bought {p.bought} time" + ("" if p.bought == 1 else "s");
            out.append(f"  {p.shop.ljust(w)}  {price}  ({times})");
        }
    }
    return "\n".join(out);
}

impl fail(message: str, status: int) -> int {
    print(f"receiptbox: {message}", file=sys.stderr);
    return status;
}

impl added_text(receipt_id: int, r: ReadReceipt) -> str {
    total = sum([cents(l.total) for l in r.lines]);
    out: list[str] = [
        f"Kept receipt {receipt_id}: {r.shop}, {r.date}, {len(r.lines)} "
        f"line{"" if len(r.lines) == 1 else "s"}, {money(total)}",
    ];
    w = max([len(l.thing) for l in r.lines]);
    for l in r.lines {
        qty = str(int(l.qty)) if l.qty == int(l.qty) else str(l.qty);
        out.append(
            f"  {l.thing.ljust(w)}  {qty.rjust(3)} x {money(cents(l.unit_price)).rjust(7)}  "
                + f"{money(cents(l.total)).rjust(8)}  {l.category.name.lower()}",
        );
    }
    return "\n".join(out);
}

impl add_photos(store: Store, paths: list[str]) -> int {
    photos: list[Photo] = [];
    problems: list[str] = [];
    seen: dict[str, str] = {};
    for path in paths {
        try {
            photo = check_photo(path);
        } except BadPhoto as e {
            problems.append(str(e));
            continue;
        }
        kept = store.kept_photo(photo.digest);
        if kept != 0 {
            problems.append(f"{path}: is kept already, as receipt {kept}");
        } elif photo.digest in seen {
            problems.append(f"{path}: is the same photo as {seen[photo.digest]}");
        } else {
            seen[photo.digest] = path;
            photos.append(photo);
        }
    }
    if problems {
        for p in problems {
            fail(p, 1);
        }
        return fail("nothing was read: no photo was sent to the model", 1);
    }
    missing = key_problem();
    if missing != "" {
        raise ModelUnusable(why=missing);
    }
    for photo in photos {
        r = read_photo(photo);
        receipt_id = store.add(r, photo.digest);
        print(added_text(receipt_id, r), flush=True);
    }
    return 0;
}

impl run(argv: list[str], folder: str) -> int {
    parser = make_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code is None else int(e.code);
    }
    command: str = args.command;
    store = open_store(os.path.join(folder, DB_NAME));
    try {
        if command == "shops" {
            print(shops_text(store.shops()));
        } elif command == "receipts" {
            print(receipts_text(store.receipts()));
        } elif command == "spent" {
            month: str = args.month or "";
            group: str = args.group;
            print(spent_text(store.spent(month, group), month, group));
        } elif command == "where" {
            words: list[str] = args.thing;
            print(where_text(store.where(" ".join(words))));
        } elif command == "delete" {
            number: int = args.receipt;
            gone = store.delete(number);
            print(f"Deleted receipt {gone.id}: {gone.shop}, {gone.date}, {money(gone.total)}");
        } elif command == "add" {
            paths: list[str] = args.photos;
            return add_photos(store, paths);
        } elif command == "ask" {
            missing = key_problem();
            if missing != "" {
                raise ModelUnusable(why=missing);
            }
            reading = open_store(os.path.join(folder, DB_NAME), readonly=True);
            try {
                return chat_loop(reading);
            } finally {
                reading.close();
            }
        } else {
            return fail(f"there is no command {command}", 2);
        }
    } except NotFound as e {
        return fail(str(e), 1);
    } except ModelUnusable as e {
        return fail(f"the model cannot be used: {e.why}", 3);
    } except sqlite3.Error as e {
        return fail(f"{DB_NAME} cannot be used: {e}", 1);
    } finally {
        store.close();
    }
    return 0;
}
