impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{text}</div>;
}

impl Problem(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <span>{message}</span>
        {<button className="small" onClick={onRetry}>Try again</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Allergens(names: list[str], empty: str = "") -> JsxElement {
    if len(names) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={a} className="chip">{a}</span> for a in names]}
    </span>;
}
