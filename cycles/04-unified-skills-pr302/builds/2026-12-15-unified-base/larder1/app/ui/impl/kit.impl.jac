impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="spinner" role="status"><span className="dot" />{label}</div>;
}

impl ErrorBox(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="error-box" role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Notice(message: str, tone: str = "ok") -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className={"notice " + tone}>{message}</div>;
}

impl saved_theme -> str {
    kept = localStorage.getItem("larder-theme");
    if kept is None or kept is JsNull {
        return "system";
    }
    return str(kept);
}

impl apply_theme(theme: str) {
    if theme == "system" {
        document.documentElement.removeAttribute("data-theme");
        localStorage.removeItem("larder-theme");
    } else {
        document.documentElement.setAttribute("data-theme", theme);
        localStorage.setItem("larder-theme", theme);
    }
}

impl ThemeSwitch -> JsxElement {
    has theme: str = saved_theme();

    can with [theme] entry {
        apply_theme(theme);
    }

    return <select
        className="theme-switch"
        aria-label="Colour theme"
        value={theme}
        onChange={lambda (e: any) { theme = e.target.value; }}
    >
        <option value="system">System theme</option>
        <option value="light">Light</option>
        <option value="dark">Dark</option>
    </select>;
}

impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl qty_text(amount: float) -> str {
    rounded = round(amount, 2);
    if rounded == float(int(rounded)) {
        return str(int(rounded));
    }
    return str(rounded);
}

impl unit_price(amount: float) -> str {
    if amount == 0.0 or amount >= 0.1 {
        return money(amount);
    }
    text = f"{amount:.4f}";
    while text.endswith("0") {
        text = text[:-1];
    }
    return "$" + text;
}
