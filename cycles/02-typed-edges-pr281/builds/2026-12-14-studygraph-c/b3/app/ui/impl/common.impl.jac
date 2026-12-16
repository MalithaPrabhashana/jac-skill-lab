impl Spinner(label: str = "Loading...") -> JsxElement {
    return <div className="loading"><div className="spinner" /><span>{label}</span></div>;
}

impl ErrorBox(message: str, on_retry: Callable[[], None] | None = None) -> JsxElement {
    return <div className="error-box" role="alert">
        <span>⚠️</span>
        <span className="msg">{message}</span>
        {<button className="btn sm" onClick={lambda { on_retry(); }}>Retry</button>
            if on_retry is not None
            else None}
    </div>;
}

impl Empty(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="empty-icon">{icon}</div>
        <h2>{title}</h2>
        <p className="muted">{text}</p>
        {children}
    </div>;
}

impl mastery_color(m: float, reviews: int) -> str {
    if reviews == 0 {
        return "var(--weak)";
    }
    if m >= 0.75 {
        return "var(--strong)";
    }
    if m >= 0.4 {
        return "var(--learning)";
    }
    return "var(--weak)";
}

impl mastery_band(m: float, reviews: int) -> str {
    if reviews == 0 {
        return "new";
    }
    if m >= 0.75 {
        return "strong";
    }
    if m >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl pct(m: float) -> str {
    return str(round(m * 100)) + "%";
}

impl fmt_date(ts: float) -> str {
    if ts <= 0 {
        return "";
    }
    return new(Date, ts * 1000).toLocaleDateString();
}

impl fmt_when(ts: float) -> str {
    if ts <= 0 {
        return "";
    }
    d: any = new(Date, ts * 1000);
    return d.toLocaleDateString()
        + " "
        + d.toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"});
}

impl fmt_due(ts: float) -> str {
    now_s: float = Date.now() / 1000.0;
    if ts <= now_s {
        return "due now";
    }
    days = (ts - now_s) / 86400.0;
    if days < 1 {
        hours = max(1, round(days * 24));
        return f"in {hours}h";
    }
    return f"in {round(days)}d";
}

impl error_text(e: any) -> str {
    said = "";
    try {
        said = str(e.detail);
    } except Exception {
        said = "";
    }
    if said == "" or said == "undefined" or said == "None" {
        said = str(e);
    }
    if "failed" in said and len(said) < 40 {
        return "Something went wrong on the server (" + said + "). Please try again.";
    }
    return said;
}
