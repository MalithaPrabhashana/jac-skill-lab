impl Spinner(big: bool = False) -> JsxElement {
    return <span className={"spinner big" if big else "spinner"} aria-hidden="true" />;
}

impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status"><Spinner big={True} /><span>{text}</span></div>;
}

impl ErrorBox(
    message: str, on_retry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement {
    has busy: bool = False;

    async def retry {
        if on_retry is not None {
            busy = True;
            await on_retry();
            busy = False;
        }
    }

    return <div className="error-box" role="alert">
        <span aria-hidden="true">⚠️</span>
        <span className="msg">{message}</span>
        {<button className="btn small" onClick={retry} disabled={busy}>
            {"Retrying…" if busy else "Retry"}
        </button>
            if on_retry is not None
            else None}
    </div>;
}

impl EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="icon" aria-hidden="true">{icon}</div>
        <h3>{title}</h3>
        <p>{text}</p>
        {children}
    </div>;
}

impl Meter(value: float, level: str = "") -> JsxElement {
    width = f"{max(0, min(100, int(value * 100)))}%";
    return <div className={"meter " + level}><span style={{"width": width}} /></div>;
}

impl LevelPill(level: str, mastery: float) -> JsxElement {
    names = {"weak": "Weak", "learning": "Learning", "strong": "Strong"};
    return <span className={"pill " + level}><span className={"dot " + level} />{names.get(
            level, level
        )} · {pct(mastery)}</span>;
}

impl Modal(
    title: str, on_close: Callable[[], None], children: any = None, narrow: bool = False
) -> JsxElement {
    return <div
        className="modal-scrim"
        onClick={lambda (e: any) {
            if e.target == e.currentTarget {
                on_close();
            }
        }}
    >
        <div
            className={"card modal narrow" if narrow else "card modal"}
            role="dialog"
            aria-label={title}
        >
            <div className="row between" style={{"marginBottom": "12px"}}>
                <h2 style={{"margin": "0"}}>{title}</h2>
                <button
                    className="btn ghost icon"
                    onClick={lambda { on_close(); }}
                    aria-label="Close"
                >✕</button>
            </div>
            {children}
        </div>
    </div>;
}

impl pct(value: float) -> str {
    return f"{int(round(value * 100))}%";
}

impl level_of(mastery: float) -> str {
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl fmt_date(ts: float) -> str {
    d: any = new(Date, ts * 1000);
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric", "year": "numeric"});
}

impl fmt_ago(ts: float) -> str {
    secs: float = Date.now() / 1000 - ts;
    if secs < 60 {
        return "just now";
    }
    if secs < 3600 {
        return f"{int(secs // 60)} min ago";
    }
    if secs < 86400 {
        return f"{int(secs // 3600)} h ago";
    }
    if secs < 86400 * 7 {
        return f"{int(secs // 86400)} d ago";
    }
    return fmt_date(ts);
}

impl fmt_due(ts: float) -> str {
    secs: float = ts - Date.now() / 1000;
    if secs <= 0 {
        return "due now";
    }
    if secs < 3600 {
        return f"in {max(1, int(secs // 60))} min";
    }
    if secs < 86400 {
        return f"in {int(secs // 3600)} h";
    }
    return f"in {int(round(secs / 86400))} d";
}

impl courses_changed {
    window.dispatchEvent(new(Event, "sg:courses"));
}

impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}
