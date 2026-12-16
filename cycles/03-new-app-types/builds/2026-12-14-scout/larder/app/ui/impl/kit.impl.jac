impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl qty_text(amount: float) -> str {
    if amount == round(amount) {
        return str(int(round(amount)));
    }
    return f"{amount:.2f}".rstrip("0").rstrip(".");
}

impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spin" />{label}</div>;
}

impl ErrorBox(message: str, onRetry: any = None) -> JsxElement {
    return <div className="error-box" role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={onRetry}>Retry</button> if onRetry else None}
    </div>;
}

impl Notice(message: str, good: bool = True) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className={"notice " + ("good" if good else "bad")} role="status">{message}</div>;
}

impl AllergenTags(names: list[str]) -> JsxElement {
    if len(names) == 0 {
        return <span className="muted">none</span>;
    }
    return <span className="tags">
        {[<span key={a} className={"tag a-" + a}>{a}</span> for a in names]}
    </span>;
}
