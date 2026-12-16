impl Icon(name: str, size: int = 18) -> JsxElement {
    return <svg
        width={size}
        height={size}
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
    ><path d={ICONS.get(name, "")} /></svg>;
}

impl band(mastery: float, reviews: int) -> str {
    if reviews == 0 or mastery < 0.4 {
        return "weak";
    }
    if mastery < 0.75 {
        return "learning";
    }
    return "strong";
}

impl band_color(b: str) -> str {
    if b == "strong" {
        return "var(--strong)";
    }
    if b == "learning" {
        return "var(--learning)";
    }
    return "var(--weak)";
}

impl band_label(b: str) -> str {
    if b == "strong" {
        return "Strong";
    }
    if b == "learning" {
        return "Learning";
    }
    return "Weak";
}

impl pct(v: float) -> str {
    return str(int(round(v * 100))) + "%";
}

impl err_text(e: any) -> str {
    if isinstance(e, RemoteError) {
        d = str(e.detail);
        if "failed" in d and len(d) < 40 {
            return "Something went wrong on the server. Please try again.";
        }
        return d;
    }
    return "Could not reach StudyGraph. Check your connection and try again.";
}

impl fmt_date(iso: str) -> str {
    if iso == "" {
        return "";
    }
    d: any = new(Date, iso);
    return str(d.toLocaleDateString(None, {"month": "short", "day": "numeric", "year": "numeric"}));
}

impl fmt_day(iso: str) -> str {
    if iso == "" {
        return "";
    }
    d: any = new(Date, iso + "T12:00:00");
    return str(d.toLocaleDateString(None, {"month": "short", "day": "numeric"}));
}

impl due_text(due: str) -> str {
    if due == "" {
        return "Due now";
    }
    t: any = new(Date);
    today = str(t.toISOString())[:10];
    if due <= today {
        return "Due now";
    }
    return "Next review " + fmt_day(due);
}

impl notify_courses {
    window.dispatchEvent(new(CustomEvent, "sg:courses"));
}

impl Spinner(label: str = "Loading...", big: bool = False) -> JsxElement {
    return <div className="loading" role="status">
        <div className={"spinner big" if big else "spinner"} />
        <span>{label}</span>
    </div>;
}

impl ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement
    | None {
    if message == "" {
        return None;
    }
    return <div className="error-box" role="alert">
        <Icon name="alert" />
        <div className="msg">{message}</div>
        {<button className="btn small" onClick={onRetry}>
            <Icon name="refresh" size={14} />
            {retryLabel}
        </button>
            if onRetry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="empty-icon"><Icon name={icon} size={26} /></div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl MasteryBadge(mastery: float, reviews: int) -> JsxElement {
    b = band(mastery, reviews);
    label = "New" if reviews == 0 else band_label(b) + " · " + pct(mastery);
    return <span className={"badge " + b}>{label}</span>;
}

impl Meter(value: float, color: str = "var(--accent)") -> JsxElement {
    w = str(max(0.0, min(1.0, value)) * 100) + "%";
    return <div className="meter"><span style={{"width": w, "background": color}} /></div>;
}

impl Modal(title: str, onClose: any, children: any = None, wide: bool = False) -> JsxElement {
    return <div className="modal-back" onClick={lambda { onClose(); }}>
        <div
            className="modal"
            style={{"maxWidth": "980px" if wide else "760px"}}
            onClick={lambda (e: any) { e.stopPropagation(); }}
            role="dialog"
            aria-modal="true"
        >
            <div className="modal-head">
                <h3>{title}</h3>
                <button
                    className="btn ghost icon"
                    aria-label="Close"
                    onClick={lambda { onClose(); }}
                ><Icon name="x" /></button>
            </div>
            <div className="modal-body">{children}</div>
        </div>
    </div>;
}
