impl Spinner(label: str = "") -> JsxElement {
    return <span className="spinner-wrap" role="status">
        <span className="spinner" aria-hidden="true"></span>
        {<span className="spinner-label">{label}</span> if label != "" else None}
    </span>;
}

impl ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement {
    return <div className="error-box" role="alert">
        <span className="error-icon" aria-hidden="true">!</span>
        <span className="error-text">{message}</span>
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

impl error_text(e: any) -> str {
    detail = getattr(e, "detail", None);
    text = str(detail) if detail is not None else str(e);
    if text == "" or text == "None" {
        return "Something went wrong. Please try again.";
    }
    if text.endswith(" failed") and " " not in text[:-7] {
        return "Something went wrong on the server. Please try again.";
    }
    if "Failed to fetch" in text or "NetworkError" in text {
        return "Could not reach the server. Check your connection and try again.";
    }
    return text;
}

impl when(ts: float) -> str {
    if ts <= 0 {
        return "";
    }
    secs = Date.now() / 1000 - ts;
    if secs < 60 {
        return "just now";
    }
    if secs < 3600 {
        return f"{int(secs / 60)} min ago";
    }
    if secs < 86400 {
        return f"{int(secs / 3600)} h ago";
    }
    if secs < 86400 * 7 {
        return f"{int(secs / 86400)} d ago";
    }
    return new(Date, ts * 1000).toLocaleDateString();
}

impl courses_changed {
    window.dispatchEvent(new(Event, "sg-courses"));
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
}

impl start_theme -> str {
    kept: any = localStorage.getItem("sg-theme");
    theme = "light";
    if kept == "dark" or kept == "light" {
        theme = str(kept);
    } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
        theme = "dark";
    }
    apply_theme(theme);
    return theme;
}

impl toggle_theme(current: str) -> str {
    theme = "light" if current == "dark" else "dark";
    localStorage.setItem("sg-theme", theme);
    apply_theme(theme);
    return theme;
}

impl band(mastery: float, reviews: int) -> str {
    if reviews == 0 or mastery < 0.5 {
        return "weak";
    }
    if mastery < 0.8 {
        return "learning";
    }
    return "strong";
}

impl band_color(mastery: float, reviews: int) -> str {
    b = band(mastery, reviews);
    if b == "weak" {
        return "#e5484d";
    }
    if b == "learning" {
        return "#e8b007";
    }
    return "#2f9e6a";
}

impl band_tone(mastery: float, reviews: int) -> str {
    b = band(mastery, reviews);
    if b == "weak" {
        return "red";
    }
    if b == "learning" {
        return "yellow";
    }
    return "green";
}

impl band_label(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "New";
    }
    b = band(mastery, reviews);
    if b == "weak" {
        return "Weak";
    }
    if b == "learning" {
        return "Learning";
    }
    return "Strong";
}

impl due_text(ts: float) -> str {
    secs = ts - Date.now() / 1000;
    if secs <= 0 {
        return "now";
    }
    if secs < 3600 {
        return f"in {max(1, int(secs / 60))} min";
    }
    if secs < 86400 {
        return f"in {int(secs / 3600)} h";
    }
    days = int(secs / 86400 + 0.5);
    return f"in {days} day{'s' if days != 1 else ''}";
}
