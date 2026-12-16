impl money(amount: float) -> str {
    return "$" + f"{amount:.2f}";
}

impl qty(amount: float) -> str {
    text = f"{amount:.2f}";
    if "." in text {
        text = text.rstrip("0").rstrip(".");
    }
    return text;
}

impl unit_price(amount: float) -> str {
    text = f"{amount:.4f}";
    while text.endswith("0") and len(text.split(".")[1]) > 2 {
        text = text[:-1];
    }
    return "$" + text;
}

impl problem(err: any) -> str {
    detail: str = err.detail or str(err);
    if detail.endswith(" failed") {
        return "Something went wrong on the server. Please try again.";
    }
    return detail;
}

impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{text}</div>;
}

impl ErrorBox(message: str, onRetry: any = None, retry: str = "Retry") -> JsxElement {
    return <div className="error" role="alert">
        <span>{message}</span>
        {<button onClick={onRetry}>{retry}</button> if onRetry else None}
    </div>;
}

impl AllergenChips(allergens: list[str], none: str = "No allergens") -> JsxElement {
    if len(allergens) == 0 {
        return <span className="muted small-text">{none}</span>;
    }
    return <span className="chips">
        {[<span key={a} className="chip allergen">{a}</span> for a in allergens]}
    </span>;
}

impl AllergenPicker(chosen: list[str], options: list[str], onChange: any) -> JsxElement {
    return <div className="chips">
        {[
            <span
                key={a}
                role="checkbox"
                aria-checked={a in chosen}
                tabIndex={0}
                className={"chip toggle on" if a in chosen else "chip toggle"}
                onClick={lambda { onChange([x for x in options if (x in chosen) != (x == a)]); }}
            >{a}</span>
            for a in options
        ]}
    </div>;
}
