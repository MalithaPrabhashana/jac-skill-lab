impl month_given(month: str) -> str {
    m = month.strip();
    if m != "" and re.fullmatch(r"\d{4}-\d{2}", m) is None {
        raise ValueError(f"a month is YYYY-MM, such as 2026-05, not '{month}'");
    }
    return m;
}

impl today -> str {
    return datetime.date.today().isoformat();
}

impl shops -> list[ShopRow] {
    return shop_rows();
}

impl receipts(month: str = "") -> list[ReceiptRow] {
    return receipt_rows(month_given(month));
}

impl receipt(number: int) -> list[LineRow] {
    return receipt_lines(number);
}

impl spent(month: str = "", split: str = "") -> Spent {
    s = split.strip().lower();
    if s not in ["", "shop", "category"] {
        raise ValueError("split is 'shop', 'category' or empty");
    }
    return spending(month_given(month), s);
}

impl where_bought(thing: str) -> list[ThingPrices] {
    return prices_of(thing);
}

impl things(category: str = "") -> list[ThingRow] {
    return thing_rows(category);
}
