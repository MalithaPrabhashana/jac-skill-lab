impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status">
        <span className="spinner" aria-hidden="true" />
        {text}
    </div>;
}

impl Notice(kind: str, text: str, retry: any = None, label: str = "Try again") -> JsxElement
    | None {
    if text == "" {
        return None;
    }
    return <div className={"notice " + kind} role={"alert" if kind == "error" else "status"}>
        <span>{text}</span>
        {<button type="button" className="secondary" onClick={retry}>{label}</button>
            if retry is not None
            else None}
    </div>;
}

impl AllergenChips(allergens: list[str], none_text: str = "none") -> JsxElement {
    if len(allergens) == 0 {
        return <span className="chip plain">{none_text}</span>;
    }
    return <span className="chips">
        {[<span key={a} className="chip">{a}</span> for a in allergens]}
    </span>;
}

impl saved_theme -> str {
    kept: any = localStorage.getItem("larder-theme");
    if kept is not None and kept is not JsNull and (kept == "dark" or kept == "light") {
        return kept;
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl show_theme(theme: str, keep: bool) {
    document.documentElement.setAttribute("data-theme", theme);
    if keep {
        localStorage.setItem("larder-theme", theme);
    }
}

impl error_text(err: any, doing: str) -> str {
    detail: any = getattr(err, "detail", None);
    if detail is None or detail == "" {
        return f"Couldn't {doing}. Check your connection and try again.";
    }
    return f"Couldn't {doing}: {detail}";
}
