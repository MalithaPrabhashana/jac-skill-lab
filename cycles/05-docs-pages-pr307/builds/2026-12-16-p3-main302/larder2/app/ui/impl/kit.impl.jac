impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl unit_price(x: float) -> str {
    if x == 0.0 {
        return "$0";
    }
    if x >= 0.1 {
        return f"${x:.2f}";
    }
    return f"${x:.4f}";
}

impl Loading(text: str = "Loading…") -> JsxElement {
    return <p className="loading" role="status">
        <span className="spinner" aria-hidden="true" />
        {text}
    </p>;
}

impl Problem(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement
    | None {
    if message == "" {
        return None;
    }
    return <div className="problem" role="alert">
        <span>{message}</span>
        {<button className="btn small" type="button" onClick={onRetry}>{retryLabel}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Chips(items: list[str], tone: str = "allergen") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted">none</span>;
    }
    return <span className="chips">
        {[<span key={a} className={"chip " + tone}>{a}</span> for a in items]}
    </span>;
}
