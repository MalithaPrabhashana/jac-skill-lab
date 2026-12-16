impl load_theme -> str {
    saved: any = localStorage.getItem("sg-theme");
    if saved == "dark" or saved == "light" {
        return str(saved);
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
}

impl ThemeToggle -> JsxElement {
    has theme: str = load_theme();

    def flip {
        chosen = "light" if theme == "dark" else "dark";
        localStorage.setItem("sg-theme", chosen);
        apply_theme(chosen);
        theme = chosen;
    }

    return <button
        className="icon-btn"
        title={"Switch to light mode" if theme == "dark" else "Switch to dark mode"}
        aria-label="Toggle dark mode"
        onClick={lambda { flip(); }}
    >{"☀" if theme == "dark" else "☾"}</button>;
}
