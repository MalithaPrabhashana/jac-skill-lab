impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = localStorage.getItem("larder-theme") or "auto";

    place = useLocation();
    path = place.pathname;
    open_page = path == "/login";

    async can with [path] entry {
        name = await signed_in_as();
        who = name;
        checked = True;
        if name == "" and path != "/login" {
            navigate("/login");
        } elif name != "" and path == "/login" {
            navigate("/");
        }
    }

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
        localStorage.setItem("larder-theme", theme);
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def next_theme {
        theme = {"auto": "dark", "dark": "light", "light": "auto"}[theme];
    }

    def tab(to: str, label: str) -> JsxElement {
        active = path == to or (to != "/" and path.startswith(to));
        return <Link to={to} className={"tab" + (" on" if active else "")}>{label}</Link>;
    }

    bar = <header className="bar">
        <Link to="/" className="brand">🥫 Larder</Link>
        {<nav className="tabs">
            {tab("/", "Recipes")}
            {tab("/larder", "Larder")}
            {tab("/paste", "Paste a recipe")}
            {tab("/plan", "Week plan")}
            {tab("/shopping", "Shopping list")}
        </nav>
            if who != ""
            else <span className="grow" />}
        <div className="bar-end">
            <button
                className="btn ghost small"
                onClick={next_theme}
                title="Switch between automatic, dark and light"
            >
                {"🌓 Auto" if theme == "auto" else ("🌙 Dark" if theme == "dark" else "☀️ Light")}
            </button>
            {<span className="who">{who}</span> if who != "" else None}
            {<button className="btn ghost small" onClick={leave}>Log out</button>
                if who != ""
                else None}
        </div>
    </header>;

    return <div className="frame">
        {bar}
        <main className="page">
            {<Outlet />
                if (checked and (who != "" or open_page))
                else <div className="loading"><span className="spin" />Loading…</div>}
        </main>
    </div>;
}
