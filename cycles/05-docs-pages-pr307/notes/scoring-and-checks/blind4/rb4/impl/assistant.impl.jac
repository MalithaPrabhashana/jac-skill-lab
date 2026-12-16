impl list_shops -> list[ShopTotal] {
    return shop_totals();
}

impl list_receipts(month: str) -> list[ReceiptSummary] {
    return receipt_summaries(month);
}

impl show_receipt(number: int) -> ReceiptDetail | None {
    return receipt_detail(number);
}

impl spent_on(month: str, group: str) -> Spending {
    return spending(month, group);
}

impl prices_of(thing: str) -> list[ThingPrices] {
    return where_bought(thing);
}

impl list_things -> list[str] {
    return thing_names();
}

impl answer(message: str, history: list[Message]) -> str {
    said: list[str] = [];
    try {
        for event in ASK(message, datetime.date.today().isoformat(), history) {
            if event.kind == ByEventKind.TEXT and event.text {
                if not said {
                    print("receiptbox> ", end="");
                }
                print(event.text, end="", flush=True);
                said.append(event.text);
            }
        }
    } except (ByError, CodecError) as e {
        if said {
            print();
        }
        raise model_problem(e);
    }
    print("" if said else "receiptbox> (no answer)");
    return "".join(said);
}

impl chat {
    print("Ask about your spending. An empty line, `quit` or Ctrl-D ends the chat.");
    history: list[Message] = [];
    while True {
        try {
            line = input("you> ");
        } except EOFError {
            print();
            return;
        } except KeyboardInterrupt {
            print();
            return;
        }
        text = line.strip();
        if not text or text.lower() in ["quit", "exit", "bye"] {
            return;
        }
        answer(text, history);
    }
}
