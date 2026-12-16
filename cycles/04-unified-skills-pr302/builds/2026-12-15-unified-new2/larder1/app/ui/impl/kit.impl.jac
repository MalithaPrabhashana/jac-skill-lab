impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl qty_text(x: float) -> str {
    r = round(x, 2);
    if r == int(r) {
        return str(int(r));
    }
    return str(r);
}

impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="spinner" role="status"><span className="spin" />{label}</div>;
}

impl ErrorBox(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="error" role="alert">
        <span>{message}</span>
        {<button className="ghost" onClick={onRetry}>Retry</button> if onRetry else None}
    </div>;
}

impl AllergenTags(items: list[str], none_text: str = "") -> JsxElement {
    if len(items) == 0 {
        return <span className="muted">{none_text}</span>;
    }
    return <span className="tags">
        {[<span key={a} className={"tag a-" + a}>{a}</span> for a in items]}
    </span>;
}

impl AllergenPicker(chosen: list[str], onChange: any) -> JsxElement {
    def flip(a: str) {
        if a in chosen {
            onChange([x for x in chosen if x != a]);
        } else {
            onChange([x for x in ALLERGENS if x in chosen or x == a]);
        }
    }

    return <div className="picker">
        {[
            <label key={a} className={"chip" + (" on a-" + a if a in chosen else "")}>
                <input type="checkbox" checked={a in chosen} onChange={lambda { flip(a); }} />
                {a}
            </label>
            for a in ALLERGENS
        ]}
    </div>;
}

impl unit_price(x: float) -> str {
    if x != 0 and x < 0.1 {
        return "$" + str(round(x, 5));
    }
    return money(x);
}

impl plural(n: int, word: str) -> str {
    return f"{n} {word}" + ("" if n == 1 else "s");
}
