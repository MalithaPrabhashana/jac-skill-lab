impl ThemeToggle -> JsxElement {
    has dark: bool = False;

    can with entry {
        dark = document.documentElement.getAttribute("data-theme") == "dark";
    }

    def flip {
        now = not dark;
        dark = now;
        theme = "dark" if now else "light";
        document.documentElement.setAttribute("data-theme", theme);
        localStorage.setItem("larder-theme", theme);
    }

    return <button
        className="btn ghost small"
        onClick={flip}
        aria-label={"Switch to light mode" if dark else "Switch to dark mode"}
        title={"Switch to light mode" if dark else "Switch to dark mode"}
    >{"☀︎ Light" if dark else "☾ Dark"}</button>;
}
