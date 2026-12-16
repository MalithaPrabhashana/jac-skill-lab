impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl unit_price(x: float) -> str {
    if x >= 1 or x == 0 {
        return f"${x:.2f}";
    }
    return f"${x:.4f}".rstrip("0");
}

impl qty(x: float) -> str {
    r = round(x, 2);
    if abs(r - round(r)) < 0.0001 {
        return str(int(round(r)));
    }
    return str(r);
}

impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{text}</div>;
}

impl ErrorNote(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <span>{message}</span>
        {<button onClick={onRetry}>Try again</button> if onRetry is not None else None}
    </div>;
}

impl AllergenTags(allergens: list[str], none_text: str = "") -> JsxElement {
    if len(allergens) == 0 {
        return <span className="muted small">{none_text}</span>;
    }
    return <span>{[<span key={a} className="tag">{a}</span> for a in allergens]}</span>;
}

impl AllergenPicker(chosen: list[str], onChange: any) -> JsxElement {
    def flip(a: str) {
        if a in chosen {
            onChange([x for x in chosen if x != a]);
        } else {
            onChange([x for x in ALLERGEN_CHOICES if x in chosen or x == a]);
        }
    }

    return <div className="checks" role="group" aria-label="Allergens">
        {[
            <label key={a} className={"check on" if a in chosen else "check"}>
                <input type="checkbox" checked={a in chosen} onChange={lambda { flip(a); }} />
                {a}
            </label>
            for a in ALLERGEN_CHOICES
        ]}
    </div>;
}
