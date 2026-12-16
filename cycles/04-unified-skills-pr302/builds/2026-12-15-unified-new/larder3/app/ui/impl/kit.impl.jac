impl Loading(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{label}</div>;
}

impl ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <span>{message}</span>
        {<button className="small danger" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenChips(items: list[str], none_label: str = "") -> JsxElement {
    if len(items) == 0 {
        return <span className="meta">{none_label}</span>;
    }
    return <span className="chips">
        {[<span className="chip" key={a}>{a}</span> for a in items]}
    </span>;
}

impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl unit_price(amount: float) -> str {
    if amount == 0.0 {
        return "$0";
    }
    if amount >= 1.0 {
        return f"${amount:.2f}";
    }
    shown = f"{amount:.5f}".rstrip("0").rstrip(".");
    return "$" + shown;
}

impl amount(qty: float, unit: str) -> str {
    shown = str(round(qty, 2));
    if shown.endswith(".0") {
        shown = shown[:-2];
    }
    if unit == "piece" {
        return shown + (" piece" if qty == 1.0 else " pieces");
    }
    if unit == "servings" {
        return shown + (" serving" if qty == 1.0 else " servings");
    }
    return shown + " " + unit;
}
