impl current_theme -> str {
    t = document.documentElement.getAttribute("data-theme");
    return "dark" if t == "dark" else "light";
}

impl ThemeToggle -> JsxElement {
    has theme: str = current_theme();

    def flip {
        next = "light" if theme == "dark" else "dark";
        document.documentElement.setAttribute("data-theme", next);
        window.localStorage.setItem("larder-theme", next);
        theme = next;
    }

    label = "Switch to light mode" if theme == "dark" else "Switch to dark mode";
    return <button className="ghost small" onClick={flip} aria-label={label} title={label}>
        {"☀️" if theme == "dark" else "🌙"}
    </button>;
}
