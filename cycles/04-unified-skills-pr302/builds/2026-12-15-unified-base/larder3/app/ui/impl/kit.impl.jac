impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl unit_price(amount: float) -> str {
    if amount >= 0.1 or amount == 0 {
        return f"${amount:.2f}";
    }
    return f"${amount:.4f}";
}

impl qty_text(amount: float) -> str {
    if amount == round(amount) {
        return str(int(amount));
    }
    return str(round(amount, 2));
}

impl problem(e: any) -> str {
    detail: any = e.detail;
    if detail {
        return str(detail);
    }
    return "Something went wrong. Check your connection and try again.";
}

impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status">
        <span className="spinner" aria-hidden="true" />
        {label}
    </div>;
}

impl ErrorBox(message: str, onRetry: Callable[[], any] | None = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    retry = onRetry;
    return <div className="alert" role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={lambda { retry(); }}>Retry</button>
            if retry is not None
            else None}
    </div>;
}

impl Chips(names: list[str], empty: str = "") -> JsxElement {
    if len(names) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={n} className={"chip a-" + n}>{n}</span> for n in names]}
    </span>;
}
