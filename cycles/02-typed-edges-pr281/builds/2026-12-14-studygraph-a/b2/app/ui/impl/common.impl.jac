impl Spinner(label: str = "") -> JsxElement {
    return <span className="spinner-wrap" role="status">
        <span className="spinner" aria-hidden="true"></span>
        {<span className="spinner-label">{label}</span> if label != "" else None}
    </span>;
}

impl ErrorBox(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="error-box" role="alert">
        <span className="error-icon" aria-hidden="true">!</span>
        <span className="error-text">{message}</span>
        {<button className="btn btn-small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(title: str, text: str, icon: str = "", children: any = None) -> JsxElement {
    return <div className="empty-state">
        {<div className="empty-icon" aria-hidden="true">{icon}</div> if icon != "" else None}
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl error_text(e: any) -> str {
    detail = getattr(e, "detail", None);
    if detail is not None and str(detail) != "" {
        return str(detail);
    }
    return str(e);
}

impl fmt_date(ts: float) -> str {
    if ts <= 0.0 {
        return "";
    }
    return new(Date, ts * 1000.0).toLocaleDateString(
        None, {"month": "short", "day": "numeric", "year": "numeric"}
    );
}

impl fmt_when(ts: float) -> str {
    if ts <= 0.0 {
        return "";
    }
    return new(Date, ts * 1000.0).toLocaleString(
        None, {"month": "short", "day": "numeric", "hour": "numeric", "minute": "2-digit"}
    );
}

impl current_theme -> str {
    kept = localStorage.getItem("studygraph-theme");
    if kept == "dark" or kept == "light" {
        return str(kept);
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
    localStorage.setItem("studygraph-theme", theme);
    window.dispatchEvent(new(CustomEvent, "studygraph:theme"));
}

impl announce_change {
    window.dispatchEvent(new(CustomEvent, "studygraph:changed"));
}
