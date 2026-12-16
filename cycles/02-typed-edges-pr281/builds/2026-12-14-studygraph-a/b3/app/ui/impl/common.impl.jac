impl Spinner(label: str = "") -> JsxElement {
    return <span className="spinner-wrap" role="status">
        <span className="spinner" aria-hidden="true"></span>
        {<span>{label}</span> if label != "" else None}
    </span>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="empty-icon" aria-hidden="true">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl ErrorBox(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement {
    return <div className="error-box" role="alert">
        <span className="error-icon" aria-hidden="true">!</span>
        <span className="error-text">{message}</span>
        {<button className="btn btn-small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl emit(name: str) {
    window.dispatchEvent(new(CustomEvent, name));
}

impl timeago(iso: str) -> str {
    then: float = Date.parse(iso);
    now: float = Date.now();
    secs = int((now - then) / 1000);
    if secs < 60 {
        return "just now";
    }
    if secs < 3600 {
        return f"{int(secs / 60)} min ago";
    }
    if secs < 86400 {
        return f"{int(secs / 3600)} h ago";
    }
    days = int(secs / 86400);
    return "yesterday" if days == 1 else f"{days} days ago";
}
