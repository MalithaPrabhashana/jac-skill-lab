impl get_today -> str {
    return date.today().isoformat();
}

impl get_shops -> list[ShopRow] {
    return shops_list();
}

impl get_receipts(month: str = "") -> list[ReceiptRow] {
    return receipts_list(month);
}

impl get_receipt_lines(receipt: int) -> list[LineRow] {
    found = receipt_lines(receipt);
    return found if found is not None else [];
}

impl get_spent(month: str = "", group: str = "") -> Spending {
    return spending(month, group if group in ["shop", "category"] else "");
}

impl get_where(thing: str) -> list[WhereBought] {
    return where_bought(thing);
}

impl get_things -> list[ThingRow] {
    return things_list();
}

impl talk(message: str) -> str {
    whole = "";
    print("receiptbox> ", end="", flush=True);
    try {
        for event in answer(message) {
            if event.kind == ByEventKind.TEXT {
                print(event.text, end="", flush=True);
            } elif event.kind == ByEventKind.DONE {
                whole = event.text;
            }
        }
    } except (ByError, CodecError) as e {
        print();
        raise ModelUnusable(model_trouble(e));
    }
    print();
    return whole;
}

impl run_chat(read_line: Callable[[str], str]) {
    check_key();
    print("Ask about your spending. An empty line, `quit` or Ctrl-D ends the chat.");
    while True {
        try {
            line = read_line("you> ").strip();
        } except (EOFError, KeyboardInterrupt) {
            print();
            return;
        }
        if not line or line.lower() in ["quit", "exit", "bye"] {
            return;
        }
        talk(line);
    }
}
