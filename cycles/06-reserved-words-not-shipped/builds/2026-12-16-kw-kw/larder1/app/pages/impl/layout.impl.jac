impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "light";

    where = useLocation();
    path = where.pathname;
    on_login = path == "/login";

    async can with entry {
        saved = localStorage.getItem("larder_theme");
        if saved == "dark" or saved == "light" {
            theme = saved;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            theme = "dark";
        }
        me = await signed_in_as();
        who = me;
        ready = True;
        if me == "" and path != "/login" {
            navigate("/login");
        } elif me != "" and path == "/login" {
            navigate("/");
        }
    }

    can with [theme] entry {
        document.documentElement.dataset.theme = theme;
    }

    def flip {
        next_theme = "light" if theme == "dark" else "dark";
        theme = next_theme;
        localStorage.setItem("larder_theme", next_theme);
    }

    async def leave {
        await sign_out();
        window.location.assign("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        here_now = path == to or (to != "/" and path.startsWith(to));
        return <Link to={to} className={"tab active" if here_now else "tab"}>{label}</Link>;
    }

    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand">
                    <span className="brand-mark" aria-hidden="true">L</span>
                    <span>Larder</span>
                </Link>
                {<nav className="tabs" aria-label="Main">
                    {tab("/", "Recipes")}
                    {tab("/larder", "Larder")}
                    {tab("/paste", "Paste a recipe")}
                    {tab("/plan", "Week plan")}
                </nav>
                    if who != ""
                    else <span className="spacer"></span>}
                <div className="account">
                    <button
                        type="button"
                        className="btn ghost icon"
                        onClick={flip}
                        aria-label={"Switch to light mode" if theme == "dark" else "Switch to dark mode"}
                        title="Light or dark"
                    >{"☀" if theme == "dark" else "☾"}</button>
                    {<span className="who">{who}</span> if who != "" else None}
                    {<button type="button" className="btn ghost" onClick={leave}>Log out</button>
                        if who != ""
                        else None}
                </div>
            </div>
        </header>
        <main className="content">
            {<Outlet />
                if ready and (who != "" or on_login)
                else <div className="state loading" role="status">
                    <span className="spinner" aria-hidden="true"></span>
                    <span>Loading…</span>
                </div>}
        </main>
    </div>;
}
