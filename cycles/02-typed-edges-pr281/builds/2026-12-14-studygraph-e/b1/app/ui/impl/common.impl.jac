impl Spinner(label: str = "Loading...") -> JsxElement {
    return <div className="loading"><span className="spinner big"></span><span>{label}</span></div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="icon">{icon}</div>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
    </div>;
}

impl ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement
    | None {
    if message == "" {
        return None;
    }
    return <div className="error-box" role="alert">
        <span>⚠</span>
        <span className="msg">{message}</span>
        {<button className="btn small" onClick={onRetry}>{retryLabel}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl ProgressBar(percent: int) -> JsxElement {
    return <div className="progress"><div style={{"width": f"{percent}%"}}></div></div>;
}

impl mastery_band(mastery: float, reviews: int) -> str {
    if reviews == 0 and mastery <= 0.0 {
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

impl band_color(band: str) -> str {
    return f"var(--{band})";
}

impl band_label(band: str) -> str {
    labels = {"new": "Not quizzed yet", "weak": "Weak", "learning": "Learning", "strong": "Strong"};
    return labels.get(band, band);
}

impl percent(x: float) -> str {
    return f"{round(x * 100)}%";
}

impl error_text(e: any) -> str {
    detail = "";
    try {
        detail = str(e.detail);
    } except Exception {
        detail = "";
    }
    if detail == "" or detail == "undefined" or detail.endswith(" failed") {
        return "Something went wrong talking to the server. Please try again.";
    }
    return detail;
}
