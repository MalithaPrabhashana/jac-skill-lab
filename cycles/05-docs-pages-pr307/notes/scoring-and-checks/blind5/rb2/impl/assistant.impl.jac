impl store_now -> Store {
    if kept is None {
        raise RuntimeError("no receipts are open");
    }
    return kept;
}

impl list_shops -> list[ShopInfo] {
    return [
        ShopInfo(name=s.name, receipts=s.receipts, spent=s.spent / 100)
        for s in store_now().shops()
    ];
}

impl list_receipts -> list[ReceiptInfo] {
    return [
        ReceiptInfo(receipt=r.id, shop=r.shop, date=r.date, lines=r.lines, total=r.total / 100)
        for r in store_now().receipts()
    ];
}

impl spending(month: str = "", split: str = "") -> list[Spend] {
    group = split.strip().lower();
    if group not in ["", "shop", "category"] {
        raise ValueError("split is 'shop', 'category' or empty");
    }
    return [
        Spend(key=t.key, amount=t.spent / 100)
        for t in store_now().spent(month.strip(), group)
    ];
}

impl purchases(
    month: str = "", shop: str = "", category: str = "", thing: str = "", receipt: int = 0
) -> list[Bought] {
    rows = store_now().lines(
        receipt_id=receipt,
        month=month.strip(),
        shop=shop.strip(),
        category=category.strip(),
        thing=thing.strip(),
    );
    return [
        Bought(
            receipt=l.receipt,
            date=l.date,
            shop=l.shop,
            thing=l.thing,
            category=l.category,
            qty=l.qty,
            unit_price=l.unit / 100,
            total=l.total / 100,
        )
        for l in rows
    ];
}

impl prices(thing: str) -> list[Prices] {
    return [
        Prices(
            thing=t.thing,
            shops=[
                PriceSeen(
                    shop=p.shop,
                    lowest=p.lowest / 100,
                    highest=p.highest / 100,
                    times_bought=p.bought,
                )
                for p in t.shops
            ],
        )
        for t in store_now().where(thing)
    ];
}

impl context_now(today: str) -> str {
    months = sorted(set([r.date[0:7] for r in store_now().receipts()]));
    kept_months = ", ".join(months) if months else "none yet";
    return f"Today is {today}. The kept receipts are from these months: {kept_months}.";
}

impl tool_note(event: ByEvent) -> str {
    shown = [f"{k} {v}" for (k, v) in event.args.items() if v not in ["", 0, None]];
    return f"[{event.tool}" + (": " + ", ".join(shown) if shown else "") + "]";
}

impl answer_turn(events: Iterator[ByEvent]) -> str {
    written: list[str] = [];
    try {
        for event in events {
            if event.kind == ByEventKind.TEXT {
                written.append(event.text);
                print(event.text, end="", flush=True);
            } elif event.kind == ByEventKind.TOOL_CALL {
                print(tool_note(event), file=sys.stderr, flush=True);
            }
        }
    } except (ByError, CodecError) as e {
        print(flush=True);
        raise ModelUnusable(why=model_problem(e));
    }
    print(flush=True);
    return "".join(written);
}

impl chat_loop(store: Store) -> int {
    kept = store;
    context = context_now(datetime.date.today().isoformat());
    history: list[Message] = [];
    print("Ask about your spending. An empty line, exit or Ctrl-D ends the chat.", flush=True);
    while True {
        try {
            line = input("you> ");
        } except EOFError {
            print();
            break;
        } except KeyboardInterrupt {
            print();
            break;
        }
        text = line.strip();
        if text == "" or text.lower() in ["exit", "quit", "bye"] {
            break;
        }
        try {
            answer_turn(chat(text, history, context));
        } except KeyboardInterrupt {
            print();
            break;
        }
    }
    return 0;
}
