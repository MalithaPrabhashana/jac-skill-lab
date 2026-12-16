impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status">
        <span className="spinner" />
        <span>{text}</span>
    </div>;
}

impl Notice(text: str, kind: str = "info") -> JsxElement | None {
    if text == "" {
        return None;
    }
    return <div className={"notice " + kind} role={"alert" if kind == "error" else "status"}>
        {text}
    </div>;
}

impl Retry(text: str, onRetry: any, busy: bool = False) -> JsxElement | None {
    if text == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <div>{text}</div>
        <div className="actions">
            <button className="small" disabled={busy} onClick={onRetry}>
                {"Retrying…" if busy else "Try again"}
            </button>
        </div>
    </div>;
}

impl Chips(items: list[str], empty: str = "") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={a} className="chip">{a}</span> for a in items]}
    </span>;
}

impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl amount(x: float) -> str {
    text = f"{x:.3f}".rstrip("0").rstrip(".");
    return text if text != "" else "0";
}

impl unit_price(p: float) -> str {
    if p >= 0.01 or p == 0 {
        return f"${p:.2f}";
    }
    return "$" + f"{p:.5f}".rstrip("0");
}
