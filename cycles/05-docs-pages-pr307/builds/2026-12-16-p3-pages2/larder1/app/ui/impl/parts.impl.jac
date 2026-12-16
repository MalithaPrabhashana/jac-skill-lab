impl Loading(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status">
        <span className="spinner" aria-hidden="true"></span>
        {label}
    </div>;
}

impl ErrorNote(message: str, onRetry: any = None, retry_label: str = "Try again") -> JsxElement
    | None {
    if message == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <span>{message}</span>
        {<button className="small" onClick={onRetry}>{retry_label}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenChips(allergens: list[str], none_label: str = "") -> JsxElement | None {
    if len(allergens) == 0 {
        if none_label == "" {
            return None;
        }
        return <span className="chip good">{none_label}</span>;
    }
    return <span className="chips">
        {[<span key={a} className="chip">{a}</span> for a in allergens]}
    </span>;
}

impl money(amount: float) -> str {
    return "$" + f"{amount:.2f}";
}

impl quantity(amount: float) -> str {
    text = f"{amount:.2f}";
    if "." in text {
        text = text.rstrip("0").rstrip(".");
    }
    return text;
}

impl unit_price(amount: float) -> str {
    if amount >= 1 or amount == 0 {
        return money(amount);
    }
    text = f"{amount:.4f}".rstrip("0");
    if len(text.split(".")[1]) < 2 {
        text = f"{amount:.2f}";
    }
    return "$" + text;
}
