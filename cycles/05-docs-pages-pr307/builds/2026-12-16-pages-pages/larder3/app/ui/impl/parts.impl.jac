impl money(x: float) -> str {
    if x != 0 and abs(x) < 0.01 {
        return f"${x:.4f}";
    }
    return f"${x:.2f}";
}

impl amount(x: float) -> str {
    if x == int(x) {
        return str(int(x));
    }
    return f"{x:.2f}".rstrip("0").rstrip(".");
}

impl Loading(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status">
        <span className="spinner" aria-hidden="true"></span>
        {label}
    </div>;
}

impl ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <span>{message}</span>
        {<button className="small ghost" onClick={onRetry}>Try again</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenChips(items: list[str], none_label: str = "No allergens") -> JsxElement {
    if len(items) == 0 {
        return <span className="chip ok">{none_label}</span>;
    }
    return <span className="chips">
        {[<span key={a} className="chip">{a}</span> for a in items]}
    </span>;
}
