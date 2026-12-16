impl NavLink(to: str, label: str, path: str) -> JsxElement {
    on = path == to or (to != "/" and path.startswith(to));
    return <Link to={to} className={"active" if on else ""}>{label}</Link>;
}

impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "light";

    loc = useLocation();
    path: str = loc.pathname;

    can with entry {
        kept = __getLocalStorage("larder_theme");
        if kept == "dark" or kept == "light" {
            theme = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            theme = "dark";
        }
    }

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
    }

    async can with [path] entry {
        me = await signed_in_as();
        who = me;
        ready = True;
        if me == "" and path != "/login" {
            navigate("/login");
        } elif me != "" and path == "/login" {
            navigate("/");
        }
    }

    def flip {
        chosen = "light" if theme == "dark" else "dark";
        theme = chosen;
        __setLocalStorage("larder_theme", chosen);
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    themeButton = <button
        className="ghost small"
        onClick={flip}
        aria-label="Switch light or dark theme"
    >{"☀ Light" if theme == "dark" else "☾ Dark"}</button>;

    if who == "" {
        return <div>
            <header className="topbar">
                <div className="topbar-inner">
                    <span className="brand">Lar<span>der</span></span>
                    <span className="nav" />
                    {themeButton}
                </div>
            </header>
            <main className="page">{<Outlet /> if ready and path == "/login" else None}</main>
        </div>;
    }

    return <div>
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand">Lar<span>der</span></Link>
                <nav className="nav" aria-label="Main">
                    <NavLink to="/" label="Recipes" path={path} />
                    <NavLink to="/larder" label="Larder" path={path} />
                    <NavLink to="/import" label="Import" path={path} />
                    <NavLink to="/plan" label="Week plan" path={path} />
                    <NavLink to="/shopping" label="Shopping list" path={path} />
                </nav>
                <div className="who">
                    {themeButton}
                    <span>{who}</span>
                    <button className="small" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="page"><Outlet /></main>
    </div>;
}
