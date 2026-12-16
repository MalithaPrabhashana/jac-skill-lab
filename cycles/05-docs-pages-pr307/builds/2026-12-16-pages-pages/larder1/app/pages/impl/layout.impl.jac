impl layout -> JsxLayout {
    has who: str = "";
    has checking: bool = True;
    has theme: str = "";

    where = useLocation();

    async can with entry {
        saved = window.localStorage.getItem("larder-theme");
        if saved == "light" or saved == "dark" {
            theme = saved;
            document.documentElement.setAttribute("data-theme", saved);
        }
        me = await signed_in_account();
        who = me.user if me is not None else "";
        checking = False;
    }

    def flip {
        dark_now = theme == "dark"
            or (theme == "" and window.matchMedia("(prefers-color-scheme: dark)").matches);
        picked = "light" if dark_now else "dark";
        theme = picked;
        window.localStorage.setItem("larder-theme", picked);
        document.documentElement.setAttribute("data-theme", picked);
    }

    async def leave {
        await sign_out();
        who = "";
    }

    def tab(to: str, label: str) -> JsxElement {
        on = where.pathname == to
            or (to != "/" and where.pathname.startsWith(to))
            or (to == "/recipes" and where.pathname.startsWith("/recipe/"));
        return <Link
            to={to}
            className={"active" if on else ""}
            aria-current={"page" if on else None}
        >{label}</Link>;
    }

    if checking {
        return <div className="boot"><Spinner label="Opening your larder…" /></div>;
    }
    if who == "" {
        return <AuthPanel onDone={lambda (u: str) { who = u; }} />;
    }
    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand">Lar<span>der</span></Link>
                <nav className="nav" aria-label="Main">
                    {tab("/", "Larder")}
                    {tab("/recipes", "Recipes")}
                    {tab("/paste", "Paste a recipe")}
                    {tab("/plan", "Week plan")}
                </nav>
                <div className="who">
                    <button
                        className="small ghost"
                        type="button"
                        onClick={flip}
                        aria-label="Switch light or dark mode"
                    >
                        {"☀︎ Light"
                            if theme == "dark"
                            else "☾ Dark" if theme == "light" else "◐ Theme"}
                    </button>
                    <span>{who}</span>
                    <button className="small" type="button" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="content"><Outlet /></main>
    </div>;
}
