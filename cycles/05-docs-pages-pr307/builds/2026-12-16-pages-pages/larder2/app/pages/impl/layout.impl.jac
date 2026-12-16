impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "light";

    where: any = useLocation();

    async def check {
        who = await signed_in_as();
        checked = True;
    }

    def apply_theme(chosen: str) {
        theme = chosen;
        document.documentElement.setAttribute("data-theme", chosen);
        localStorage.setItem("larder-theme", chosen);
    }

    async def leave {
        await sign_out();
        who = "";
    }

    async can with entry {
        kept: any = localStorage.getItem("larder-theme");
        dark: bool = window.matchMedia("(prefers-color-scheme: dark)").matches;
        apply_theme(kept if kept == "dark" or kept == "light" else ("dark" if dark else "light"));
        await check();
    }

    def tab(to: str, label: str) -> JsxElement {
        at: str = where.pathname;
        on = at == to
            or (to != "/" and at.startswith(to))
            or (to == "/" and at.startswith("/recipe"));
        return <Link to={to} className={"active" if on else ""}>{label}</Link>;
    }

    if not checked {
        return <div className="auth-wrap">
            <span className="spinner" aria-label="Loading"></span>
        </div>;
    }
    if who == "" {
        return <AuthScreen on_done={check} />;
    }
    return <div>
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand">Larder</Link>
                <nav className="nav" aria-label="Main">
                    {tab("/", "Recipes")}
                    {tab("/larder", "Larder")}
                    {tab("/import", "Paste a recipe")}
                    {tab("/plan", "Week plan")}
                    {tab("/shopping", "Shopping list")}
                </nav>
                <div className="who">
                    <button
                        type="button"
                        className="small"
                        aria-label={"Switch to light mode" if theme == "dark" else "Switch to dark mode"}
                        onClick={lambda { apply_theme("light" if theme == "dark" else "dark"); }}
                    >{"☀ Light" if theme == "dark" else "☾ Dark"}</button>
                    <span>{who}</span>
                    <button type="button" className="small" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="content"><Outlet /></main>
    </div>;
}
