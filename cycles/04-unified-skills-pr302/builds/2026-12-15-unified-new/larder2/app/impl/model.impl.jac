impl money(value: float) -> str {
    if value > 0.0 and value < 0.01 {
        return f"${value:.4f}";
    }
    return f"${value:.2f}";
}

impl amount(qty: float) -> str {
    if qty == float(int(qty)) {
        return str(int(qty));
    }
    return f"{qty:.2f}".rstrip("0").rstrip(".");
}
