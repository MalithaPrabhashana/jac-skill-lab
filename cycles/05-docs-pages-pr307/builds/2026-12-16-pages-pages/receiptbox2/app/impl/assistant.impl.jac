impl Desk.shops -> list[ShopRow] {
    return self.book.shops();
}

impl Desk.receipts(month: str) -> list[ReceiptRow] {
    return self.book.receipts(month);
}

impl Desk.receipt_lines(receipt: int) -> list[LineRow] {
    return self.book.lines(receipt);
}

impl Desk.spending(month: str, per: str) -> Spending {
    return self.book.spent(month, per);
}

impl Desk.where_bought(thing: str) -> list[Bought] {
    return self.book.where(thing);
}

impl Desk.purchases(thing: str, category: str, shop: str, month: str) -> list[Purchase] {
    return self.book.purchases(thing, category, shop, month);
}

impl chat_with(answerer: Callable[[list[ByTool], list[Message]], dyn ByStreams] | None) {
    STAND_IN = answerer;
}

impl desk_tools(desk: Desk) -> list[ByTool] {
    return [
        desk.shops,
        desk.receipts,
        desk.receipt_lines,
        desk.spending,
        desk.where_bought,
        desk.purchases,
    ];
}

impl instructions -> str {
    today = datetime.date.today().isoformat();
    return (
        "You are Receiptbox's assistant. You answer questions about what the user spent, from the "
        "shop receipts they kept. Today is "
        + today
        + ". A month named without a year is the latest such month up to today. Look everything up "
            "with the tools and never guess a number; amounts are in the receipts' own currency, "
            "written with two decimals. Things are named as printed on the receipts, so look for a "
            "part of a name ('milk' finds 'Milk 1L'). Every tool only reads: you cannot add, "
            "change or delete anything: when asked to, say that you cannot, and give the command "
            "that does it, `receiptbox add PHOTO` or `receiptbox delete RECEIPT`. Answer briefly, "
            "in plain text for a terminal, with no Markdown tables or headings."
    );
}

impl chatter(desk: Desk, conversation: list[Message]) -> dyn ByStreams {
    tools = desk_tools(desk);
    if STAND_IN is not None {
        return STAND_IN(tools, conversation);
    }
    return llm(model=MODEL, tools=tools, conversation=conversation, system_prompt=instructions());
}
