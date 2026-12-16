impl today -> str {
    return datetime.date.today().isoformat();
}

impl list_shops -> list[ShopRow] {
    return shop_rows();
}

impl list_receipts(month: str) -> list[ReceiptRow] {
    return receipt_rows(month);
}

impl list_lines(receipt: int) -> list[LineRow] {
    return line_rows(receipt);
}

impl list_things -> list[ThingRow] {
    return thing_rows();
}

impl total_spent(month: str, split: str) -> Spending {
    return spending(month, split);
}

impl where_bought(thing: str) -> ThingPrices {
    return prices_of(thing);
}

impl start_chat {
    history.clear();
}

impl reply(message: str) -> Iterator[str] {
    try {
        for event in assistant(message) {
            if event.kind == ByEventKind.TEXT {
                yield event.text;
            }
        }
    } except (ByError, CodecError) as e {
        raise ModelFailed(explain(e));
    }
}
