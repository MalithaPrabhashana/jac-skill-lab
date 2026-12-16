impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl trim_number(x: float) -> str {
    text = f"{x:.4f}".rstrip("0").rstrip(".");
    return text if text != "" else "0";
}

impl unit_price(price: float, unit: str) -> str {
    if price >= 1.0 {
        return f"${price:.2f} / {unit}";
    }
    return f"${trim_number(price)} / {unit}";
}

impl amount(qty: float, unit: str) -> str {
    shown = trim_number(round(qty, 2));
    if unit == "piece" {
        return shown + (" piece" if qty == 1.0 else " pieces");
    }
    return shown + " " + unit;
}

impl Spinner(label: str) -> JsxElement {
    return <div className="loading" role="status" aria-live="polite">
        <span className="spinner" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="error-note" role="alert">
        <span className="error-icon" aria-hidden="true">!</span>
        <p>{message}</p>
        {<button type="button" className="btn btn-small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenChips(items: list[str], empty: str = "") -> JsxElement {
    if not items {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={a} className={"chip chip-" + a}>{a}</span> for a in items]}
    </span>;
}

impl EmptyState(title: str, children: any = None) -> JsxElement {
    return <div className="empty"><p className="empty-title">{title}</p>{children}</div>;
}
