impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div class="loading" role="status">
        <span class="spinner" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl ErrorNote(message: str, retry: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    return <div class="error-note" role="alert">
        <p><strong>Something went wrong.</strong> {message}</p>
        <button type="button" class="btn" onClick={retry}>Try again</button>
    </div>;
}

impl Notice(message: str, tone: str = "info") -> JsxElement {
    return <p class={"notice " + tone} role="status">{message}</p>;
}

impl Empty(title: str, hint: str) -> JsxElement {
    return <div class="empty"><p class="empty-title">{title}</p><p class="muted">{hint}</p></div>;
}

impl Chips(names: list[str], none_text: str = "") -> JsxElement {
    return <span class="chips">
        {[<span class={"chip chip-" + n}>{n}</span> for n in names]}
        {<span class="muted small">{none_text}</span> if len(names) == 0 else None}
    </span>;
}

impl money(x: float) -> str {
    return "$" + f"{x:.2f}";
}

impl unit_price(x: float) -> str {
    text = f"{x:.4f}".rstrip("0").rstrip(".");
    return "$" + (text if text != "" else "0");
}

impl qty_text(x: float) -> str {
    text = f"{x:.2f}".rstrip("0").rstrip(".");
    return text if text != "" else "0";
}

impl parse_number(text: str) -> float {
    cleaned = text.strip().replace(",", ".");
    if cleaned == "" {
        return -1.0;
    }
    try {
        value = float(cleaned);
        if value != value {
            return -1.0;
        }
        return value;
    } except ValueError {
        return -1.0;
    }
}
