impl Spinner(label: str = "Loading") -> JsxElement {
    return <div className="spinner-row" role="status">
        <span className="spinner" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement {
    return <div className="error-box" role="alert">
        <div className="error-text"><strong>Something went wrong.</strong> {message}</div>
        {<button className="btn btn-small" onClick={onRetry}>{retryLabel}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="empty-icon" aria-hidden="true">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl ProgressBar(percent: int, failed: bool = False) -> JsxElement {
    width = f"{max(3, min(100, percent))}%";
    return <div className={"bar" + (" bar-failed" if failed else "")}>
        <div className="bar-fill" style={{"width": width}}></div>
    </div>;
}

impl mastery_level(m: float) -> str {
    if m >= 0.75 {
        return "strong";
    }
    if m >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl mastery_color(m: float) -> str {
    level = mastery_level(m);
    if level == "strong" {
        return "#22a06b";
    }
    if level == "learning" {
        return "#e2a400";
    }
    return "#e5484d";
}

impl pct(m: float) -> str {
    return f"{round(m * 100)}%";
}

impl MasteryBadge(m: float) -> JsxElement {
    level = mastery_level(m);
    return <span className={"badge badge-" + level}>{level} · {pct(m)}</span>;
}

impl short_date(stamp: float) -> str {
    if stamp <= 0 {
        return "";
    }
    d = new(Date, stamp * 1000);
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric"});
}

impl when_due(stamp: float) -> str {
    nowms = Date.now();
    if stamp * 1000 <= nowms {
        return "due now";
    }
    days = round((stamp * 1000 - nowms) / 86400000);
    if days <= 0 {
        return "due today";
    }
    if days == 1 {
        return "due tomorrow";
    }
    return f"due in {days} days";
}

impl error_text(e: any) -> str {
    detail = e.detail or str(e);
    if detail == "" {
        return "Please try again.";
    }
    return detail;
}

impl saved_theme -> str {
    t = __getLocalStorage("studygraph_theme");
    if t == "dark" or t == "light" {
        return t;
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
    __setLocalStorage("studygraph_theme", theme);
}
