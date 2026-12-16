impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spin" />{label}</div>;
}

impl ErrorBox(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="error" role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Empty(children: any) -> JsxElement {
    return <div className="empty">{children}</div>;
}

impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl qty(x: float) -> str {
    if x == float(int(x)) {
        return str(int(x));
    }
    return str(round(x, 2));
}

impl unit_price(x: float) -> str {
    text = f"{x:.4f}";
    while text.endswith("0") and len(text.split(".")[1]) > 2 {
        text = text[:-1];
    }
    return "$" + text;
}

impl amount_text(q: float, unit: str) -> str {
    if unit == "g" and q >= 1000 {
        return f"{qty(q / 1000)} kg";
    }
    if unit == "ml" and q >= 1000 {
        return f"{qty(q / 1000)} l";
    }
    if unit == "piece" {
        whole = int(q) if q == float(int(q)) else int(q) + 1;
        hint = "" if q == float(int(q)) else f" (buy {whole})";
        return f"{qty(q)} piece" + ("" if q == 1.0 else "s") + hint;
    }
    return f"{qty(q)} {unit}";
}
