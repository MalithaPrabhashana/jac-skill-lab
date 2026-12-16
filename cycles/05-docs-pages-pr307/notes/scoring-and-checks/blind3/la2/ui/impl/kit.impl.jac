impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl unit_price(x: float) -> str {
    if x >= 0.1 {
        return f"${x:.2f}";
    }
    return f"${x:.4f}";
}

impl amount(x: float) -> str {
    if x == round(x) {
        return str(int(round(x)));
    }
    return str(round(x, 2));
}

impl Spinner(label: str) -> JsxElement {
    return <span className="spinner" role="status">{label}</span>;
}

impl Notice(text: str, kind: str = "error", onRetry: any = None) -> JsxElement | None {
    if text == "" {
        return None;
    }
    return <div className={"notice " + kind} role={"alert" if kind == "error" else "status"}>
        <span>{text}</span>
        {<button className="small" type="button" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenTags(items: list[str]) -> JsxElement {
    if len(items) == 0 {
        return <span className="tag plain">none</span>;
    }
    return <span>{[<span key={a} className="tag">{a}</span> for a in items]}</span>;
}
