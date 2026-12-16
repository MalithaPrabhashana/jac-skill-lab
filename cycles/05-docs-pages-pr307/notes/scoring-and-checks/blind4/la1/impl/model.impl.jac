impl qty_text(x: float) -> str {
    if x == float(int(x)) {
        return str(int(x));
    }
    return f"{x:.2f}".rstrip("0").rstrip(".");
}
