impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has open: bool = False;

    path = useLocation().pathname;

    async can with [path] entry {
        me = await signed_in_as();
        who = me;
        checked = True;
        open = False;
        if me == "" and path != "/login" {
            navigate("/login");
        }
        if me != "" and path == "/login" {
            navigate("/");
        }
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        on = path == to or (to != "/" and path.startsWith(to));
        return <Link to={to} className={"tab" + (" on" if on else "")}>{label}</Link>;
    }

    if not checked {
        return <div className="center"><Spinner /></div>;
    }
    if who == "" {
        return <main className="page narrow"><Outlet /></main>;
    }
    return <div>
        <header className="bar">
            <Link to="/" className="brand">Larder</Link>
            <button
                className="ghost icon menu"
                aria-label="Menu"
                onClick={lambda { open = not open; }}
            >☰</button>
            <nav className={"tabs" + (" open" if open else "")}>
                {tab("/larder", "Larder")}
                {tab("/recipes", "Recipes")}
                {tab("/import", "Import")}
                {tab("/plan", "Week plan")}
                {tab("/shopping", "Shopping list")}
            </nav>
            <div className="who">
                <ThemeToggle />
                <span className="muted user">{who}</span>
                <button className="ghost" onClick={leave}>Log out</button>
            </div>
        </header>
        <main className="page"><Outlet /></main>
    </div>;
}
