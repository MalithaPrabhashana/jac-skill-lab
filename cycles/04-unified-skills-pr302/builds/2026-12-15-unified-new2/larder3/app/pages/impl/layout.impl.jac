impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "";
    has menu: bool = False;

    loc = useLocation();
    path = str(loc.pathname);

    can with entry {
        saved = str(localStorage.getItem("larder-theme") or "");
        if saved == "" {
            dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
            saved = "dark" if dark else "light";
        }
        theme = saved;
    }

    can with [theme] entry {
        if theme != "" {
            document.documentElement.setAttribute("data-theme", theme);
            localStorage.setItem("larder-theme", theme);
        }
    }

    async can with [path] entry {
        menu = False;
        me = str(await signed_in_as());
        who = me;
        ready = True;
        if me == "" and path != "/login" {
            navigate("/login");
        } elif me != "" and path == "/login" {
            navigate("/");
        }
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def nav_class(target: str) -> str {
        if target == "/" {
            return "nav-link active" if path == "/" else "nav-link";
        }
        return "nav-link active" if path.startswith(target) else "nav-link";
    }

    links = [
        ("/", "Home"),
        ("/recipes", "Recipes"),
        ("/larder", "Larder"),
        ("/import", "Import"),
        ("/plan", "Week plan"),
        ("/shopping", "Shopping list"),
    ];

    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand"><span className="brand-mark">L</span>Larder</Link>
                {<button
                    className="menu-toggle"
                    aria-label="Menu"
                    onClick={lambda { menu = not menu; }}
                >☰</button>
                    if who != ""
                    else None}
                {<nav className={"nav open" if menu else "nav"}>
                    {[
                        <Link key={href} to={href} className={nav_class(href)}>{label}</Link>
                        for (href, label) in links
                    ]}
                </nav>
                    if who != ""
                    else None}
                <div className="topbar-right">
                    <button
                        className="icon-btn"
                        aria-label="Switch light and dark"
                        title="Switch light and dark"
                        onClick={lambda { theme = "light" if theme == "dark" else "dark"; }}
                    >{"☀" if theme == "dark" else "☾"}</button>
                    {<span className="who">{who}</span> if who != "" else None}
                    {<button className="btn btn-ghost btn-sm" onClick={leave}>Log out</button>
                        if who != ""
                        else None}
                </div>
            </div>
        </header>
        <main className="content">
            {<Outlet />
                if ready and (who != "" or path == "/login")
                else <div className="loading-page"><span className="spinner" /> Loading…</div>}
        </main>
    </div>;
}
