impl Spinner(label: str = "", big: bool = False, center: bool = False) -> JsxElement {
    return <div className={"loading" + (" center" if center else "")} role="status">
        <div className={"spinner" + (" big" if big else "")}></div>
        <span>{label}</span>
    </div>;
}

impl ErrorBox(
    message: str, onRetry: any = None, title: str = "Something went wrong"
) -> JsxElement {
    return <div className="error-box" role="alert">
        <div className="msg"><strong>{title}</strong><div>{message}</div></div>
        {<button className="btn small" onClick={onRetry}>Retry</button> if onRetry else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="icon" aria-hidden="true">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl mastery_level(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "new";
    }
    if mastery < 0.4 {
        return "weak";
    }
    if mastery < 0.75 {
        return "learning";
    }
    return "strong";
}

impl level_color(level: str) -> str {
    if level == "weak" {
        return "var(--weak)";
    }
    if level == "learning" {
        return "var(--learning)";
    }
    if level == "strong" {
        return "var(--strong)";
    }
    return "var(--new)";
}

impl level_label(level: str) -> str {
    if level == "weak" {
        return "Weak";
    }
    if level == "learning" {
        return "Learning";
    }
    if level == "strong" {
        return "Strong";
    }
    return "Not quizzed yet";
}

impl level_badge(level: str) -> str {
    if level == "weak" {
        return "badge bad";
    }
    if level == "learning" {
        return "badge warn";
    }
    if level == "strong" {
        return "badge ok";
    }
    return "badge";
}

impl pct(x: float) -> str {
    return str(int(round(x * 100))) + "%";
}

impl nice_date(stamp: str) -> str {
    if stamp == "" {
        return "";
    }
    d = new(Date, stamp);
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric", "year": "numeric"});
}

impl saved_theme -> str {
    saved = str(localStorage.getItem("sg_theme") or "");
    if saved == "dark" or saved == "light" {
        return saved;
    }
    return "dark" if window.matchMedia("(prefers-color-scheme: dark)").matches else "light";
}

impl apply_theme(mode: str) {
    document.documentElement.setAttribute("data-theme", mode);
    localStorage.setItem("sg_theme", mode);
}

impl ThemeToggle -> JsxElement {
    has mode: str = saved_theme();

    def flip {
        nxt = "light" if mode == "dark" else "dark";
        apply_theme(nxt);
        mode = nxt;
    }

    return <button
        className="btn ghost theme-toggle block"
        onClick={flip}
        aria-label="Switch light or dark mode"
    >{"☀️ Light mode" if mode == "dark" else "🌙 Dark mode"}</button>;
}
