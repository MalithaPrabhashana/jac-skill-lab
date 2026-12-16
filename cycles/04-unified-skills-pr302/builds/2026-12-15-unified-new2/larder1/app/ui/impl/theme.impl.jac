impl ThemeToggle -> JsxElement {
    has theme: str = window.localStorage.getItem("larder-theme") or "";

    can with [theme] entry {
        if theme == "" {
            document.documentElement.removeAttribute("data-theme");
        } else {
            document.documentElement.setAttribute("data-theme", theme);
        }
    }

    def flip {
        dark = theme == "dark"
            or (theme == "" and window.matchMedia("(prefers-color-scheme: dark)").matches);
        theme = "light" if dark else "dark";
        window.localStorage.setItem("larder-theme", theme);
    }

    return <button
        className="ghost icon"
        title="Switch light and dark"
        aria-label="Switch light and dark"
        onClick={flip}
    >
        ◐
    </button>;
}
