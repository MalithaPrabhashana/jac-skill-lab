impl Icon(name: str) -> JsxElement {
    return <svg className="icon" viewBox="0 0 24 24" aria-hidden="true">
        <path d={PATHS[name]} />
    </svg>;
}

impl said(e: RemoteError) -> str {
    if isinstance(e, RemoteUnavailable) or "Failed to fetch" in e.detail {
        return "StudyGraph can't be reached. Check your connection, then try again.";
    }
    if "signed-in caller" in e.detail {
        return "You've been signed out. Reload the page to sign in again.";
    }
    if e.detail.endswith(" failed") {
        return "Something went wrong on the server. Nothing you saved is lost, so try again.";
    }
    return e.detail;
}

impl band_class(mastery: float) -> str {
    return {Band.WEAK: "weak", Band.LEARNING: "learning", Band.STRONG: "strong"}[band(mastery)];
}

impl band_name(mastery: float) -> str {
    return {Band.WEAK: "Weak", Band.LEARNING: "Learning", Band.STRONG: "Strong"}[band(mastery)];
}

impl percent(share: float) -> str {
    return f"{round(share * 100)}%";
}

impl plural(n: int, one: str) -> str {
    return f"{n} {one}" if n == 1 else f"{n} {one}s";
}

impl date_of(at: float) -> str {
    return new(Date, at * 1000).toLocaleDateString(JsNone(), {"day": "numeric", "month": "short"});
}

impl when_due(at: float) -> str {
    days = (at - Date.now() / 1000) / 86400;
    if days <= 0 {
        return "Due now";
    }
    if days <= 1 {
        return "Due within a day";
    }
    return "Due " + date_of(at);
}

impl JsNone -> any {
    return None;
}

impl Ring(mastery: float, size: int = 18) -> JsxElement {
    return <svg
        className={"ring " + band_class(mastery)}
        viewBox="0 0 20 20"
        width={size}
        height={size}
        aria-hidden="true"
    >
        <circle className="ring-track" cx="10" cy="10" r="7.5" />
        <circle
            className="ring-fill"
            cx="10"
            cy="10"
            r="7.5"
            pathLength="100"
            strokeDasharray={f"{mastery * 100} 100"}
            transform="rotate(-90 10 10)"
        />
    </svg>;
}

impl MasteryBar(mastery: float, label: str) -> JsxElement {
    return <div
        className={"bar " + band_class(mastery)}
        role="meter"
        aria-label={label}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={round(mastery * 100)}
    ><span style={{"width": percent(mastery)}} /></div>;
}

impl Busy(label: str) -> JsxElement {
    return <p className="busy" role="status">
        <span className="spinner" aria-hidden="true" />
        {label}
    </p>;
}

impl Problem(
    text: str, onRetry: Callable[[], any] | None = None, action: str = "Try again"
) -> JsxElement {
    return <div className="problem" role="alert">
        <p>{text}</p>
        {<button type="button" className="button small" onClick={onRetry}>{action}</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Empty(title: str, text: str, children: any = None) -> JsxElement {
    return <section className="empty">
        <svg viewBox="0 0 120 72" aria-hidden="true">
            <path d="M22 50 58 18 98 44M22 50 98 44" />
            <circle className="weak" cx="22" cy="50" r="10" />
            <circle className="learning" cx="58" cy="18" r="12" />
            <circle className="strong" cx="98" cy="44" r="9" />
        </svg>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
    </section>;
}

impl Sheet(
    title: str, onClose: Callable[[], any], children: any, wide: bool = False
) -> JsxElement {
    has box: Ref[any] = Ref(None);

    can with entry {
        box.current.showModal();
    }

    return <dialog
        ref={box}
        className={"sheet wide" if wide else "sheet"}
        aria-label={title}
        onClose={onClose}
        onClick={lambda (e: any) { box.current.close() if e.target == box.current else None }}
    >
        <div className="sheet-body">
            <header>
                <h2>{title}</h2>
                <button
                    type="button"
                    className="quiet"
                    aria-label="Close"
                    onClick={lambda { box.current.close() }}
                ><Icon name="close" /></button>
            </header>
            {children}
        </div>
    </dialog>;
}

impl Confirm(
    title: str,
    text: str,
    action: str,
    onYes: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], any],
) -> JsxElement {
    has busy: bool = False;
    has problem: str = "";

    async def go {
        busy = True;
        problem = "";
        try {
            await onYes();
        } except RemoteError as e {
            problem = said(e);
            busy = False;
        }
    }

    return <Sheet title={title} onClose={onClose}>
        <p>{text}</p>
        {<Problem text={problem} /> if problem else None}
        <div className="actions">
            <button type="button" className="button danger" disabled={busy} onClick={go}>
                {action}
            </button>
            <button type="button" className="button plain" onClick={onClose}>Keep it</button>
        </div>
    </Sheet>;
}
