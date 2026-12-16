impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status" aria-live="polite">
        <span className="spinner" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl ErrorNote(message: str, onRetry: any = None, label: str = "Try again") -> JsxElement {
    return <div className="error-note" role="alert">
        <span className="error-icon" aria-hidden="true">!</span>
        <span className="error-text">{message}</span>
        {<button type="button" className="btn small" onClick={onRetry}>{label}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Notice(message: str, ok: bool = True) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className={"notice " + ("good" if ok else "bad")} role="status">{message}</div>;
}

impl AllergenChips(items: list[str], empty: str = "none") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[
            <span key={a} className={"chip allergen-" + a}>{a}</span>
            for a in ALLERGENS
            if a in items
        ]}
    </span>;
}
