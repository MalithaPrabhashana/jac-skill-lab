impl money(value: float) -> str {
    return f"${value:.2f}";
}

impl amount(qty: float) -> str {
    if qty == int(qty) {
        return str(int(qty));
    }
    return f"{qty:.2f}".rstrip("0").rstrip(".");
}

impl unit_price(value: float) -> str {
    if value >= 1 or value == 0 {
        return money(value);
    }
    return "$" + f"{value:.5f}".rstrip("0").rstrip(".");
}
