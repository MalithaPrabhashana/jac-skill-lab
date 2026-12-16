impl saved_theme -> str {
    kept = __getLocalStorage("studygraph_theme");
    if kept == "dark" or kept == "light" {
        return kept;
    }
    return "dark" if window.matchMedia("(prefers-color-scheme: dark)").matches else "light";
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
}

impl ThemeToggle -> JsxElement {
    has theme: str = saved_theme();

    def flip {
        next_theme = "light" if theme == "dark" else "dark";
        theme = next_theme;
        apply_theme(next_theme);
        __setLocalStorage("studygraph_theme", next_theme);
    }

    dark = theme == "dark";

    return <button className="quiet wide" onClick={flip}>
        <Icon name={"sun" if dark else "moon"} />
        {"Light mode" if dark else "Dark mode"}
    </button>;
}
