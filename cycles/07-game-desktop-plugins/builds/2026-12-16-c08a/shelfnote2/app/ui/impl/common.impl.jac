impl window_key -> str {
    got: any = new(URLSearchParams, window.location.search).get("k");
    if got is None or got is JsNull {
        return "";
    }
    return str(got);
}

impl when(changed: float) -> str {
    d: any = new(Date, changed * 1000.0);
    now: any = new(Date);
    if d.toDateString() == now.toDateString() {
        return str(d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"}));
    }
    if d.getFullYear() == now.getFullYear() {
        return str(d.toLocaleDateString([], {"month": "short", "day": "numeric"}));
    }
    return str(d.toLocaleDateString([], {"year": "numeric", "month": "short", "day": "numeric"}));
}

impl hear(does: Callable[[str, any], None]) -> any {
    listener = lambda (e: any) { does(str(e.detail.what), e.detail.value); };
    window.addEventListener("webwindow", listener);
    return listener;
}

impl unhear(listener: any) {
    if listener is not None {
        window.removeEventListener("webwindow", listener);
    }
}

impl failure(e: Exception) -> str {
    if isinstance(e, RemoteError) {
        said: any = getattr(e, "detail", None);
        if said {
            return str(said);
        }
    }
    return str(e);
}

impl untitled(title: str) -> str {
    return title if title.strip() else "Untitled";
}

impl first_line(text: str) -> str {
    for line in text.splitlines() {
        if line.strip() {
            return line.strip();
        }
    }
    return "No text";
}

impl later_focus(box: any) {
    setTimeout(
        lambda {
            if box.current is not None {
                box.current.focus();
                box.current.select();
            }
        },
        0,
    );
}

impl window_intent -> str {
    got: any = new(URLSearchParams, window.location.search).get("do");
    if got is None or got is JsNull {
        return "";
    }
    return str(got);
}

impl size_text(size: int) -> str {
    if size < 1024 {
        return f"{size} byte{'' if size == 1 else 's'}";
    }
    amount = size / 1024.0;
    for unit in ["KB", "MB", "GB"] {
        if amount < 1024.0 or unit == "GB" {
            return f"{amount:.1f} {unit}" if amount < 10.0 else f"{round(amount)} {unit}";
        }
        amount = amount / 1024.0;
    }
    return f"{size} bytes";
}
