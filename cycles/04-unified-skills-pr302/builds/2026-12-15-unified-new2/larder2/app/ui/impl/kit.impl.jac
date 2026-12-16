impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl unit_price(price: float) -> str {
    if price >= 0.1 or price == 0.0 {
        return f"${price:.2f}";
    }
    return "$" + f"{price:.5f}".rstrip("0");
}

impl amount(q: float) -> str {
    if q == float(int(q)) {
        return str(int(q));
    }
    return f"{q:.2f}".rstrip("0").rstrip(".");
}

impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="spinner-row" role="status">
        <span className="spinner"></span>
        <span>{label}</span>
    </div>;
}

impl Problem(text: str, retry: any = None, label: str = "Try again") -> JsxElement | None {
    if text == "" {
        return None;
    }
    return <div className="problem" role="alert">
        <span>{text}</span>
        {<button className="secondary small" onClick={retry}>{label}</button>
            if retry is not None
            else None}
    </div>;
}

impl Chips(items: list[str], empty: str = "") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={a} className={"chip " + a}>{a}</span> for a in items]}
    </span>;
}
