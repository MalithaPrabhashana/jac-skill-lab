impl Spinner(label: str = "") -> JsxElement {
    return <div className="spinner-row" role="status">
        <span className="spinner" />
        {<span>{label}</span> if label != "" else None}
    </div>;
}

impl ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement {
    return <div className="error-box" role="alert">
        <span className="error-icon">!</span>
        <div className="error-text">{message}</div>
        {<button className="btn btn-small" onClick={onRetry}>{retryLabel}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty-state">
        <div className="empty-icon">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl mastery_band(m: float) -> str {
    if m < 0.4 {
        return "weak";
    }
    if m < 0.75 {
        return "learning";
    }
    return "strong";
}

impl mastery_color(m: float) -> str {
    if m < 0.4 {
        return "#e5484d";
    }
    if m < 0.75 {
        return "#f5a524";
    }
    return "#30a46c";
}

impl pct(m: float) -> str {
    return str(round(m * 100)) + "%";
}

impl courses_changed {
    window.dispatchEvent(new(Event, "sg-courses"));
}

impl error_text(e: any) -> str {
    d = getattr(e, "detail", None);
    if d is not None and str(d) != "" {
        return str(d);
    }
    return "Something went wrong. Check your connection and try again.";
}
