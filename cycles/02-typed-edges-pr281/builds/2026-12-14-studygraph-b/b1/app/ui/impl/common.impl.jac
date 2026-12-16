impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><span className="spinner" />{label}</div>;
}

impl ErrorBox(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="error-box" role="alert">
        <span className="msg">{message}</span>
        {<button className="btn sm" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="icon">{icon}</div>
        <h3>{title}</h3>
        <p className="muted">{text}</p>
        {children}
    </div>;
}

impl error_text(e: any) -> str {
    detail = getattr(e, "detail", None);
    if detail is not None and str(detail) != "" {
        text = str(detail);
        if text.endswith(" failed") {
            return "Something went wrong on the server. Please try again.";
        }
        return text[0].upper() + text[1:];
    }
    return "Could not reach the server. Check your connection and try again.";
}

impl mastery_level(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "weak";
    }
    if mastery < 0.4 {
        return "weak";
    }
    if mastery < 0.75 {
        return "learning";
    }
    return "strong";
}

impl level_label(level: str) -> str {
    if level == "strong" {
        return "Strong";
    }
    if level == "learning" {
        return "Learning";
    }
    return "Weak";
}

impl current_theme -> str {
    saved: any = window.localStorage.getItem("sg_theme");
    if saved == "dark" or saved == "light" {
        return str(saved);
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
    window.localStorage.setItem("sg_theme", theme);
}

impl percent(x: float) -> str {
    return str(round(x * 100)) + "%";
}
