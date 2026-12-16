impl Icon(name: str) -> JsxElement {
    return <svg className="icon" viewBox="0 0 24 24" aria-hidden="true">
        <path d={ICONS[name]} />
    </svg>;
}

impl Spinner(label: str = "Loading") -> JsxElement {
    return <div className="spinner-row" role="status">
        <span className="spinner" aria-hidden="true" />
        {label}
    </div>;
}

impl Problem(text: str, again: any = None, label: str = "Try again") -> JsxElement {
    return <div className="problem" role="alert">
        <p>{text}</p>
        {<button className="btn small" onClick={again}><Icon name="retry" />{label}</button>
            if again is not None
            else None}
    </div>;
}

impl Empty(title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <svg className="empty-art" viewBox="0 0 120 60" aria-hidden="true">
            <path d="M22 44 60 16l38 28M22 44h76" />
            <circle cx="22" cy="44" r="8" />
            <circle cx="60" cy="16" r="10" />
            <circle cx="98" cy="44" r="8" />
        </svg>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
    </div>;
}

impl Dialog(title: str, on_close: Callable[[], None], children: any) -> JsxElement {
    has box: Ref[any] = Ref(None);
    has keys: Ref[any] = Ref(None);

    can with entry {
        keys.current = lambda (e: any) {
            if e.key == "Escape" {
                on_close();
            }
        };
        window.addEventListener("keydown", keys.current);
        box.current.focus();
    }

    can with exit {
        window.removeEventListener("keydown", keys.current);
    }

    return <div className="overlay" onClick={lambda { on_close(); }}>
        <div
            className="dialog"
            role="dialog"
            aria-modal="true"
            aria-label={title}
            tabIndex={-1}
            ref={box}
            onClick={lambda (e: any) { e.stopPropagation(); }}
        >
            <header>
                <h2>{title}</h2>
                <button className="icon-btn" aria-label="Close" onClick={lambda { on_close(); }}>
                    <Icon name="close" />
                </button>
            </header>
            {children}
        </div>
    </div>;
}

impl said(e: any) -> str {
    if isinstance(e, RemoteRejected) {
        return e.detail;
    }
    if isinstance(e, RemoteUnavailable) or isinstance(e, RemoteTimeout) {
        return "StudyGraph can't be reached right now. Check your connection and try again.";
    }
    if isinstance(e, RemoteError) {
        return "Something went wrong on our side. Nothing was lost; try again.";
    }
    return "Something went wrong. Try again.";
}

impl day_text(seconds: float) -> str {
    made: any = new(Date, seconds * 1000);
    return str(
        made.toLocaleDateString(None, {"month": "short", "day": "numeric", "year": "numeric"})
    );
}

impl percent(part: float) -> str {
    return f"{round(part * 100)}%";
}

impl courses_changed {
    window.dispatchEvent(new(Event, "studygraph:courses"));
}

impl tz -> int {
    now: any = new(Date);
    back: int = now.getTimezoneOffset();
    return -back;
}
