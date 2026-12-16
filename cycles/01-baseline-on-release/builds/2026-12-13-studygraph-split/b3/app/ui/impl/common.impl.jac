impl Spinner(label: str = "Loading...") -> JsxElement {
    return <div className="loading"><span className="spinner"></span><span>{label}</span></div>;
}

impl ErrorBox(
    message: str,
    retry: Callable[[], Coroutine[any, any, None]] | None = None,
    label: str = "Try again",
) -> JsxElement {
    return <div className="error-box" role="alert">
        <div><strong>Something went wrong. </strong><span>{message}</span></div>
        {<button className="btn small" onClick={retry}>{label}</button>
            if retry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="emoji">{icon}</div>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
    </div>;
}

impl ProgressBar(percent: int) -> JsxElement {
    return <div className="progress"><div style={{"width": f"{percent}%"}}></div></div>;
}

impl mastery_level(mastery: float, reviews: int) -> str {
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

impl mastery_color(level: str) -> str {
    if level == "weak" or level == "new" {
        return "var(--weak)";
    }
    if level == "learning" {
        return "var(--learning)";
    }
    return "var(--strong)";
}

impl pct(x: float) -> str {
    return f"{int(round(x * 100))}%";
}

impl emit_courses_changed {
    window.dispatchEvent(new(CustomEvent, "sg-courses"));
}
