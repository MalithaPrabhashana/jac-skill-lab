impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl amount(qty: float) -> str {
    if qty == int(qty) {
        return str(int(qty));
    }
    return f"{qty:.2f}".rstrip("0").rstrip(".");
}

impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{label}</div>;
}

impl ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement {
    return <div className="error-box" role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={onRetry}>{retryLabel}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl AllergenChips(allergens: list[str], empty: str = "") -> JsxElement {
    if len(allergens) == 0 {
        return <span className="muted">{empty}</span>;
    }
    return <span className="chips">
        {[<span key={a} className={"chip a-" + a}>{a}</span> for a in allergens]}
    </span>;
}

impl AllergenPicker(picked: list[str], onPick: any) -> JsxElement {
    return <div className="allergen-picker">
        {[
            <label key={a} className={"pick" + (" on" if a in picked else "")}>
                <input
                    type="checkbox"
                    checked={a in picked}
                    onChange={lambda (e: any) { onPick([x for x in ALLERGEN_LIST if (x in picked and x != a) or (x == a and e.target.checked)]); }}
                />
                {a}
            </label>
            for a in ALLERGEN_LIST
        ]}
    </div>;
}
