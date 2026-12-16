impl money(amount: float) -> str {
    if amount == 0 {
        return "$0.00";
    }
    if abs(amount) >= 0.1 {
        return "$" + f"{amount:.2f}";
    }
    return "$" + f"{amount:.4f}".rstrip("0");
}

impl amount(value: float) -> str {
    rounded = round(value, 2);
    if rounded == int(rounded) {
        return str(int(rounded));
    }
    return f"{rounded:.2f}".rstrip("0").rstrip(".");
}

impl unit_price(price: float, unit: str) -> str {
    return money(price) + " / " + unit;
}

impl bulk_price(price: float, unit: str) -> str {
    if unit == "g" {
        return money(price * 1000) + " / kg";
    }
    if unit == "ml" {
        return money(price * 1000) + " / L";
    }
    return money(price) + " each";
}

impl measure(qty: float, unit: str) -> str {
    if unit == "g" and qty >= 1000 {
        return amount(qty / 1000) + " kg";
    }
    if unit == "ml" and qty >= 1000 {
        return amount(qty / 1000) + " L";
    }
    if unit == "piece" {
        return amount(qty) + (" piece" if qty == 1 else " pieces");
    }
    return amount(qty) + " " + unit;
}
