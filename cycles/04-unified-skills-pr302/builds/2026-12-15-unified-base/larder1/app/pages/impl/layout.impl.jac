impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;

    place = useLocation();
    path = str(place.pathname);
    on_login = path == "/login";

    async can with [path] entry {
        name = await signed_in_as();
        who = name;
        checked = True;
        if name == "" and path != "/login" {
            navigate("/login");
        }
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        active = path == to
            or (to != "/" and path.startswith(to))
            or (to == "/" and path.startswith("/recipe/"));
        return <Link to={to} className={"tab active" if active else "tab"}>{label}</Link>;
    }

    return <div className="frame">
        <header className="topbar">
            <Link to="/" className="brand"><span className="brand-mark">L</span>Larder</Link>
            {<nav className="tabs">
                {tab("/", "Recipes")}
                {tab("/larder", "Larder")}
                {tab("/paste", "Import")}
                {tab("/plan", "Week plan")}
            </nav>
                if who != ""
                else None}
            <div className="top-actions">
                <ThemeSwitch />
                {<span className="who">{who}</span> if who != "" else None}
                {<button className="btn ghost small" onClick={leave}>Log out</button>
                    if who != ""
                    else None}
            </div>
        </header>
        <main className="content">
            {<Outlet /> if on_login or (checked and who != "") else <Spinner />}
        </main>
    </div>;
}
