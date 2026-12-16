impl money(v: float) -> str {
    return "$" + f"{v:.2f}";
}

impl unit_price(v: float, unit: str) -> str {
    if v < 0.1 and v > 0 {
        return "$" + f"{v:.4f}" + " / " + unit;
    }
    return "$" + f"{v:.2f}" + " / " + unit;
}

impl qty(v: float) -> str {
    if v == float(int(v)) {
        return str(int(v));
    }
    return f"{v:.2f}".rstrip("0").rstrip(".");
}

impl Chips(items: list[str], tone: str = "warn") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted small">none</span>;
    }
    return <span className="chips">
        {[<span key={a} className={"chip chip-" + tone}>{a}</span> for a in items]}
    </span>;
}

impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading-inline" role="status"><span className="spinner" /> {label}</div>;
}

impl ErrorBox(message: str, retry: any = None, retry_label: str = "Try again") -> JsxElement {
    return <div className="alert alert-error" role="alert">
        <span>{message}</span>
        {<button className="btn btn-sm btn-ghost" onClick={retry}>{retry_label}</button>
            if retry is not None
            else None}
    </div>;
}

impl Empty(title: str, children: any = None) -> JsxElement {
    return <div className="empty"><p className="empty-title">{title}</p>{children}</div>;
}
