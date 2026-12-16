impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl qty(amount: float) -> str {
    rounded = Math.round(amount * 100) / 100;
    return String(rounded);
}

impl Loading(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{label}</div>;
}

impl Notice(
    message: str, onRetry: Callable[[], any] | None = None, tone: str = "error"
) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className={"notice " + tone} role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenChips(items: list[str], empty: str = "") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={a} className={"chip allergen-" + a}>{a}</span> for a in items]}
    </span>;
}

impl AllergenPicker(value: list[str], onChange: Callable[[list[str]], None]) -> JsxElement {
    def flip(a: str) {
        if a in value {
            onChange([x for x in value if x != a]);
        } else {
            onChange([x for x in ALLERGENS if x in value or x == a]);
        }
    }
    return <div className="picker">
        {[
            <label key={a} className={"pick" + (" on" if a in value else "")}>
                <input type="checkbox" checked={a in value} onChange={lambda { flip(a); }} />
                {a}
            </label>
            for a in ALLERGENS
        ]}
    </div>;
}
