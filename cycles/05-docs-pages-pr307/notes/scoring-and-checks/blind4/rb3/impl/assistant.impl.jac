impl list_shops -> list[ShopRow] {
    return shop_rows();
}

impl list_receipts(month: str = "") -> list[ReceiptRow] {
    return receipt_rows(month);
}

impl receipt_lines(receipt: int) -> ReceiptDetail | None {
    return receipt_detail(receipt);
}

impl spent(month: str = "", split_by: str = "") -> Spending {
    return spending(month, split_by);
}

impl prices(thing: str) -> list[ThingPrices] {
    return where_bought(thing);
}

impl list_things -> list[ThingRow] {
    return thing_rows();
}

impl answerer(conversation: list[Message]) -> dyn ByStreams {
    if stand_in is not None {
        return stand_in(conversation);
    }
    return llm(tools=TOOLS, conversation=conversation, max_tokens=1500);
}

impl turn(question: str, history: list[Message], emit: Callable[[str], None]) {
    today = datetime.date.today().isoformat();
    try {
        for event in answer(question, today, history) {
            if event.kind == ByEventKind.TEXT {
                emit(event.text);
            }
        }
    } except ByError as e {
        emit("\n");
        raise ModelTrouble(model_trouble(str(e)));
    } except CodecError as e {
        emit("\n");
        raise ModelTrouble(model_trouble(f"CodecError: {e}"));
    }
}

impl chat(lines: Iterator[str], emit: Callable[[str], None]) -> int {
    history: list[Message] = [];
    turns = 0;
    for line in lines {
        question = line.strip();
        if not question {
            continue;
        }
        if question.lower() in ("exit", "quit", "bye") {
            break;
        }
        emit("receiptbox> ");
        turn(question, history, emit);
        emit("\n");
        turns += 1;
    }
    return turns;
}
