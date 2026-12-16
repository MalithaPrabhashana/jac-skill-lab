impl Spinner(label: str = "Loading…", big: bool = False) -> JsxElement {
    return <div className="loading">
        <span className={"spinner big" if big else "spinner"} />
        <span>{label}</span>
    </div>;
}

impl ErrorBox(
    message: str, onRetry: any = None, title: str = "Something went wrong"
) -> JsxElement {
    return <div className="error-box" role="alert">
        <span>⚠️</span>
        <div className="msg"><strong>{title}</strong>{message}</div>
        {<button className="btn small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="empty-icon">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl mastery_tone(m: float, reviews: int) -> str {
    if reviews == 0 or m < 0.4 {
        return "red";
    }
    if m < 0.75 {
        return "yellow";
    }
    return "green";
}

impl mastery_color(m: float, reviews: int) -> str {
    tone = mastery_tone(m, reviews);
    return "var(--" + tone + ")";
}

impl mastery_label(m: float, reviews: int) -> str {
    if reviews == 0 {
        return "New";
    }
    tone = mastery_tone(m, reviews);
    if tone == "red" {
        return "Weak";
    }
    if tone == "yellow" {
        return "Learning";
    }
    return "Strong";
}

impl pct(m: float) -> str {
    return str(round(m * 100)) + "%";
}

impl short_date(iso: str) -> str {
    if iso == "" {
        return "";
    }
    d: any = new(Date, iso);
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric", "year": "numeric"});
}

impl date_time(iso: str) -> str {
    if iso == "" {
        return "";
    }
    d: any = new(Date, iso);
    return d.toLocaleString(
        None, {"month": "short", "day": "numeric", "hour": "numeric", "minute": "2-digit"}
    );
}

impl notify_courses {
    window.dispatchEvent(new(CustomEvent, "sg:courses"));
}

impl Meter(value: float, color: str) -> JsxElement {
    width = str(max(2, round(value * 100))) + "%";
    return <div className="meter"><div style={{"width": width, "background": color}} /></div>;
}
