impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    location = useLocation();
    path = location.pathname;

    async can with entry {
        me = await signed_in_account();
        who = me.user if me is not None else "";
        ready = True;
    }

    async def leave {
        await sign_out();
        who = "";
    }

    def link(to: str, label: str) -> JsxElement {
        on = path == to
            or path.startswith(to + "/")
            or (to == "/recipes" and path.startswith("/recipe/"));
        return <Link
            to={to}
            className={"active" if on else ""}
            aria-current={"page" if on else None}
        >{label}</Link>;
    }

    if not ready {
        return <div className="boot"><Loading /></div>;
    }
    if who == "" {
        return <AuthScreen onDone={lambda (name: str) { who = name; }} />;
    }
    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand">Lar<span>der</span></Link>
                <nav className="nav" aria-label="Main">
                    {link("/recipes", "Recipes")}
                    {link("/larder", "Larder")}
                    {link("/import", "Import")}
                    {link("/plan", "Week plan")}
                </nav>
                <div className="who">
                    <ThemeToggle />
                    <span>{who}</span>
                    <button className="btn small" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="page"><Outlet /></main>
    </div>;
}
