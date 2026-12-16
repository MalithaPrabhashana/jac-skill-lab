impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="spinner-row" role="status">
        <span className="spinner" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl ErrorBox(message: str, on_retry: any = None, retry_label: str = "Try again") -> JsxElement {
    return <div className="error-box" role="alert">
        <div className="error-icon" aria-hidden="true">!</div>
        <div className="error-body"><strong>Something went wrong</strong><p>{message}</p></div>
        {<button className="btn btn-secondary" onClick={on_retry}>{retry_label}</button>
            if on_retry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty-state">
        <div className="empty-icon" aria-hidden="true">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl ProgressBar(percent: int, label: str = "") -> JsxElement {
    width = str(max(0, min(100, percent))) + "%";
    return <div className="progress">
        <div className="progress-track">
            <div className="progress-fill" style={{"width": width}}></div>
        </div>
        {<div className="progress-label">{label}</div> if label != "" else None}
    </div>;
}

impl mastery_band(m: float, reviews: int) -> str {
    if reviews == 0 {
        return "new";
    }
    if m < 0.4 {
        return "weak";
    }
    if m < 0.75 {
        return "learning";
    }
    return "strong";
}

impl mastery_label(m: float, reviews: int) -> str {
    band = mastery_band(m, reviews);
    if band == "new" {
        return "Not reviewed yet";
    }
    if band == "weak" {
        return "Weak";
    }
    if band == "learning" {
        return "Learning";
    }
    return "Strong";
}

impl pct(m: float) -> str {
    return str(round(m * 100)) + "%";
}

impl when(ts: float) -> str {
    if ts <= 0.0 {
        return "";
    }
    d: any = new(Date, ts * 1000.0);
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    month: int = d.getMonth();
    day: int = d.getDate();
    hour: int = d.getHours();
    minute: int = d.getMinutes();
    half = "AM" if hour < 12 else "PM";
    shown = hour % 12;
    if shown == 0 {
        shown = 12;
    }
    return f"{months[month]} {day}, {shown}:{minute:02d} {half}";
}

impl error_text(e: any) -> str {
    detail = e.detail or str(e);
    if "failed" in detail and len(detail) < 40 {
        return "The server could not finish that request. Please try again.";
    }
    return detail;
}
