impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has dark: bool = False;
    has menu: bool = False;

    path = useLocation().pathname;

    can with [path] entry {
        menu = False;
    }

    async can with [path] entry {
        me = await signed_in_as();
        who = me;
        checked = True;
        if me == "" and path != "/login" {
            navigate("/login");
        }
    }

    can with entry {
        attr = document.documentElement.getAttribute("data-theme");
        if attr == "dark" {
            dark = True;
        } elif attr != "light" {
            dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
        }
    }

    def flip_theme {
        mode = "light" if dark else "dark";
        dark = not dark;
        document.documentElement.setAttribute("data-theme", mode);
        localStorage.setItem("larder-theme", mode);
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        on = path == to
            or (to != "/" and path.startswith(to))
            or (to == "/" and path.startswith("/recipe"));
        return <Link to={to} className={"tab" + (" on" if on else "")}>{label}</Link>;
    }

    signed = who != "";
    return <div className="shell">
        <header className="bar">
            <Link to="/" className="brand"><span
                    className="mark"
                    aria-hidden="true"
                >L</span>Larder</Link>
            {<nav className={"tabs" + (" open" if menu else "")} aria-label="Sections">
                {tab("/", "Recipes")}
                {tab("/larder", "Larder")}
                {tab("/import", "Import")}
                {tab("/plan", "Week plan")}
                {tab("/shopping", "Shopping")}
            </nav>
                if signed
                else None}
            <div className="bar-end">
                <button
                    className="icon-btn"
                    onClick={flip_theme}
                    aria-label={"Use light mode" if dark else "Use dark mode"}
                    title={"Light mode" if dark else "Dark mode"}
                >{"☀" if dark else "☾"}</button>
                {<button
                    className="ghost small"
                    onClick={leave}
                    title={"Signed in as " + who}
                >Sign out</button>
                    if signed
                    else None}
                {<button
                    className="icon-btn menu-btn"
                    aria-label="Menu"
                    aria-expanded={menu}
                    onClick={lambda { menu = not menu; }}
                >☰</button>
                    if signed
                    else None}
            </div>
        </header>
        <main className="main">
            {<Outlet />
                if checked and (signed or path == "/login")
                else <p className="muted pad">Loading…</p>}
        </main>
    </div>;
}
