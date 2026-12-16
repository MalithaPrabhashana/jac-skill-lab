impl ThemeToggle -> JsxElement {
    has theme: str = "";

    can with entry {
        kept = localStorage.getItem("larder-theme");
        if kept == "light" or kept == "dark" {
            theme = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            theme = "dark";
        } else {
            theme = "light";
        }
    }

    can with [theme] entry {
        if theme != "" {
            document.documentElement.setAttribute("data-theme", theme);
        }
    }

    def flip {
        picked = "light" if theme == "dark" else "dark";
        localStorage.setItem("larder-theme", picked);
        theme = picked;
    }

    label = "Switch to light mode" if theme == "dark" else "Switch to dark mode";
    return <button
        type="button"
        className="icon-btn"
        onClick={flip}
        aria-label={label}
        title={label}
    >{"☀" if theme == "dark" else "☾"}</button>;
}
