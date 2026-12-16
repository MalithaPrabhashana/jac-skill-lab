impl Icon(name: str) -> JsxElement {
    return <svg className="icon" viewBox="0 0 24 24" aria-hidden="true">
        <path d={ICONS[name]} />
    </svg>;
}

impl Busy(label: str) -> JsxElement {
    return <p className="busy" role="status"><span className="spinner" />{label}</p>;
}

impl Problem(
    message: str, onRetry: Callable[[], any] | None = None, label: str = "Try again"
) -> JsxElement {
    return <div className="problem" role="alert">
        <p>{message}</p>
        {(
            <button className="small" onClick={onRetry}><Icon name="retry" />{label}</button>
                if onRetry is not None
                else None
        )}
    </div>;
}

impl Empty(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <span className="empty-mark"><Icon name={icon} /></span>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
    </div>;
}

impl Dialog(
    title: str, onClose: Callable[[], any], children: any, wide: bool = False
) -> JsxElement {
    has box: Ref[HTMLDialogElement] = Ref();

    can with entry {
        shown: any = box.current;
        if not shown.open {
            shown.showModal();
        }
    }

    def backdrop(e: any) {
        if e.target == e.currentTarget {
            onClose();
        }
    }

    def dismissed(e: any) {
        e.preventDefault();
        onClose();
    }

    return <dialog
        ref={box}
        className={"wide" if wide else ""}
        onCancel={dismissed}
        onClick={backdrop}
        aria-label={title}
    >
        <div className="dialog-body">
            <header>
                <h2>{title}</h2>
                <button className="quiet square" onClick={onClose} aria-label="Close">
                    <Icon name="close" />
                </button>
            </header>
            {children}
        </div>
    </dialog>;
}

impl Confirm(
    title: str,
    text: str,
    action: str,
    onConfirm: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], any],
) -> JsxElement {
    has busy: bool = False;
    has problem: str = "";

    async def go {
        busy = True;
        problem = "";
        try {
            await onConfirm();
        } except RemoteError as e {
            problem = told(e);
            busy = False;
        }
    }

    return <Dialog title={title} onClose={onClose}>
        <p>{text}</p>
        {<Problem message={problem} /> if problem != "" else None}
        <div className="actions">
            <button className="danger" disabled={busy} onClick={go}>{action}</button>
            <button className="quiet" onClick={onClose}>Keep it</button>
        </div>
    </Dialog>;
}

impl told(e: RemoteError) -> str {
    if isinstance(e, RemoteUnavailable) {
        return "StudyGraph can't be reached. Check your connection and try again.";
    }
    if "signed-in caller" in e.detail {
        return "Your session has ended. Reload the page to log in again.";
    }
    if e.detail.endswith(" failed") {
        return "Something went wrong on our side. Try again.";
    }
    return e.detail;
}

impl percent(share: float) -> str {
    return f"{round(share * 100)}%";
}

impl day(at: float) -> str {
    return new(Date, at * 1000).toLocaleDateString(
        None, {"day": "numeric", "month": "short", "year": "numeric"}
    );
}

impl count(n: int, one: str, many: str) -> str {
    return f"{n} {one if n == 1 else many}";
}

impl courses_changed {
    window.dispatchEvent(new(Event, "courses-changed"));
}
