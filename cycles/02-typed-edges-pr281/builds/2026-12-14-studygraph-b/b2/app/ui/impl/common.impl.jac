impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="loading"><span className="spinner"></span><span>{label}</span></div>;
}

impl ErrorBox(
    message: str, onRetry: Callable[[], None] | None = None, title: str = "Something went wrong."
) -> JsxElement {
    return <div className="error-box" role="alert">
        <div className="msg"><strong>{title}</strong> {message}</div>
        {<button className="btn small" onClick={lambda { onRetry(); }}>↻ Try again</button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="icon">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl mastery_color(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "var(--weak)";
    }
    if mastery < 0.4 {
        return "var(--weak)";
    }
    if mastery < 0.75 {
        return "var(--learning)";
    }
    return "var(--strong)";
}

impl mastery_label(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "Not quizzed yet";
    }
    if mastery < 0.4 {
        return "Weak";
    }
    if mastery < 0.75 {
        return "Learning";
    }
    return "Strong";
}

impl pct(value: float) -> str {
    return f"{round(value * 100)}%";
}

impl when(ts: float) -> str {
    if ts <= 0 {
        return "";
    }
    d: any = new(Date, ts * 1000);
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric", "year": "numeric"});
}

impl announce(name: str) {
    window.dispatchEvent(new(CustomEvent, name));
}
