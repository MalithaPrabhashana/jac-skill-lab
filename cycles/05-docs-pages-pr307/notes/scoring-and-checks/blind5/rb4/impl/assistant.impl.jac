impl list_shops -> list[ShopRow] {
    return Book().shops();
}

impl list_receipts(month: str = "", shop: str = "") -> list[ReceiptRow] {
    return Book().receipts(month=month, shop=shop);
}

impl spending(month: str = "", by_what: str = "") -> list[Spend] {
    return Book().spent(month=month, by_what=by_what);
}

impl prices(thing: str) -> list[Price] {
    return Book().where(thing);
}

impl list_things(category: str = "") -> list[Line] {
    return Book().things(category=category);
}

impl instructions -> str {
    today = time.strftime("%Y-%m-%d");
    return (
        "You are Receiptbox's assistant. You answer questions about the user's shop spending, "
        + "using only the receipts the tools read: call them for every figure, and never guess "
        + "or invent one. You can only read; you cannot add, change or delete receipts, and if "
        + "asked to, say the user can do it with receiptbox's own commands (add, delete). "
        + f"Today is {today}; a month named without a year is the most recent one with that "
        + "name not after today. Amounts carry no currency: write them with two decimals. Answer "
        + "in plain text for a terminal, without markdown, in a few short sentences or a short "
        + "list. If the receipts kept do not answer the question, say so."
    );
}
