impl list_shops -> list[ShopRow] {
    return all_shops();
}

impl list_receipts(month: str = "") -> list[ReceiptRow] {
    return all_receipts(month.strip());
}

impl list_things -> list[ThingRow] {
    return all_things();
}

impl spending(month: str = "", split: str = "") -> list[SpendRow] {
    group = split.strip().lower();
    if group == "categories" {
        group = "category";
    } elif group == "shops" {
        group = "shop";
    }
    return spent(month.strip(), group if group in ["shop", "category"] else "");
}

impl prices(thing: str) -> list[ThingPlaces] {
    return where(thing);
}

impl purchases(
    month: str = "", shop: str = "", category: str = "", thing: str = "", receipt: int = 0
) -> list[LineRow] {
    return lines_bought(month.strip(), shop, category_of(category), thing.strip(), receipt);
}

impl category_of(text: str) -> str {
    c = text.strip().lower();
    if c.endswith("s") and c != "household" {
        c = c[:-1];
    }
    return c;
}

impl use_chat_model(name: str) {
    chat_model = name;
}

impl converse(
    questions: Iterator[str],
    ask: Callable[[str, list[Message]], Iterator[ByEvent]],
    write: Callable[[str], None],
) -> list[Message] {
    history: list[Message] = [];
    for line in questions {
        question = line.strip();
        if question.lower() in ["quit", "exit", "bye"] {
            break;
        }
        if not question {
            continue;
        }
        for event in ask(question, history) {
            if event.kind == ByEventKind.TEXT {
                write(event.text);
            }
        }
        write("\n");
    }
    return history;
}
