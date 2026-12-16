impl money(amount: float) -> str {
    if amount == 0 or amount >= 0.1 {
        return f"${amount:.2f}";
    }
    return f"${amount:.2g}";
}

impl amount(quantity: float, unit: str) -> str {
    shown = str(int(quantity))
        if quantity == int(quantity)
        else f"{quantity:.2f}".rstrip("0").rstrip(".");
    if unit == "piece" {
        return shown + (" piece" if quantity == 1 else " pieces");
    }
    if unit == "servings" {
        return shown + (" serving" if quantity == 1 else " servings");
    }
    return shown + " " + unit;
}
