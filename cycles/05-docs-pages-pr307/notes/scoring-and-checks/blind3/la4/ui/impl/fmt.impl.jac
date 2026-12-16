impl money(x: float) -> str {
    if x > 0 and x < 0.01 {
        return f"${x:.4f}";
    }
    return f"${x:.2f}";
}

impl amount(x: float) -> str {
    if x == round(x) {
        return str(int(round(x)));
    }
    return f"{x:.2f}".rstrip("0").rstrip(".");
}

impl quantity(x: float, unit: str) -> str {
    if unit == "piece" {
        return amount(x) + (" piece" if x == 1 else " pieces");
    }
    if x >= 1000 {
        return amount(x / 1000) + (" kg" if unit == "g" else " l");
    }
    return amount(x) + " " + unit;
}

impl price_label(price: float, unit: str) -> str {
    if unit == "g" {
        return money(price * 1000) + " / kg";
    }
    if unit == "ml" {
        return money(price * 1000) + " / l";
    }
    return money(price) + " / piece";
}

impl bulk(unit: str) -> float {
    return 1.0 if unit == "piece" else 1000.0;
}

impl bulk_label(unit: str) -> str {
    if unit == "g" {
        return "kg";
    }
    if unit == "ml" {
        return "litre";
    }
    return "piece";
}
