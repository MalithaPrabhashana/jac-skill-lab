impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl unit_price(price: float) -> str {
    if price == 0 or price >= 0.1 {
        return f"${price:.2f}";
    }
    text = f"{price:.4f}".rstrip("0");
    return "$" + text;
}

impl amount(qty: float) -> str {
    if qty == round(qty) {
        return str(int(round(qty)));
    }
    return str(round(qty, 2));
}

impl measure(qty: float, unit: str) -> str {
    if unit == "g" and qty >= 1000 {
        return amount(qty / 1000) + " kg";
    }
    if unit == "ml" and qty >= 1000 {
        return amount(qty / 1000) + " l";
    }
    if unit == "piece" {
        whole = int(qty);
        rounded = whole if qty == whole else whole + 1;
        return amount(qty)
            + (" piece" if qty == 1 else " pieces")
            + ("" if qty == whole else f" (buy {rounded})");
    }
    return amount(qty) + " " + unit;
}

impl Loading(label: str = "Loading…") -> JsxElement {
    return <div className="state loading" role="status">
        <span className="spinner" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl Problem(message: str, retry: any = None, label: str = "Try again") -> JsxElement {
    return <div className="state problem" role="alert">
        <span className="problem-text">{message}</span>
        {<button type="button" className="btn small" onClick={retry}>{label}</button>
            if retry is not None
            else None}
    </div>;
}

impl Empty(children: any) -> JsxElement {
    return <div className="state empty">{children}</div>;
}
