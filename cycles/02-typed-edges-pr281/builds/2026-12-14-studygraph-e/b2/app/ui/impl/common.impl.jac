impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="spinner-row" role="status">
        <span className="spinner" />
        <span>{label}</span>
    </div>;
}

impl ErrorBox(message: str, onRetry: Callable[[], any] | None = None) -> JsxElement {
    return <div className="error-box" role="alert">
        <div className="error-text"><strong>Something went wrong.</strong> {message}</div>
        {<button className="btn btn-small" onClick={lambda { onRetry(); }}>Retry</button>
            if onRetry is not None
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

impl ago(t: float) -> str {
    if t <= 0.0 {
        return "";
    }
    secs = Date.now() / 1000.0 - t;
    if secs < 60.0 {
        return "just now";
    }
    if secs < 3600.0 {
        return str(int(secs / 60.0)) + " min ago";
    }
    if secs < 86400.0 {
        return str(int(secs / 3600.0)) + " h ago";
    }
    return str(int(secs / 86400.0)) + " d ago";
}

impl message_of(e: any) -> str {
    d: any = e.detail;
    if d {
        return str(d);
    }
    return str(e);
}

impl count(n: int, word: str) -> str {
    return str(n) + " " + (word if n == 1 else word + "s");
}
