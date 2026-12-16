impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "light";

    loc = useLocation();
    path: str = loc.pathname;

    async can with [path] entry {
        who = await signed_in_as();
        checked = True;
    }

    can with entry {
        kept = window.localStorage.getItem("larder-theme");
        dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
        chosen = kept or ("dark" if dark else "light");
        theme = chosen;
        document.documentElement.dataset.theme = chosen;
    }

    def flip {
        next = "light" if theme == "dark" else "dark";
        theme = next;
        document.documentElement.dataset.theme = next;
        window.localStorage.setItem("larder-theme", next);
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        on = path == to or (to != "/" and path.startswith(to));
        return <Link to={to} className={"active" if on else ""}>{label}</Link>;
    }

    if checked and who == "" and path != "/login" {
        return <Navigate to="/login" />;
    }

    return <>
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand"><span
                        className="brand-mark"
                        aria-hidden="true"
                    >L</span>Larder</Link>
                {<nav className="nav" aria-label="Main">
                    {tab("/larder", "Ingredients")}
                    {tab("/recipes", "Recipes")}
                    {tab("/paste", "Import with AI")}
                    {tab("/week", "Week plan")}
                    {tab("/shopping", "Shopping list")}
                </nav>
                    if who != ""
                    else <span className="nav"></span>}
                <div className="who">
                    <button
                        className="icon-button small"
                        onClick={flip}
                        aria-label="Switch light or dark mode"
                    >{"☀ Light" if theme == "dark" else "☾ Dark"}</button>
                    {<>
                        <span>{who}</span>
                        <button className="ghost small" onClick={leave}>Log out</button>
                    </>
                        if who != ""
                        else None}
                </div>
            </div>
        </header>
        <main className="page">{<Outlet /> if checked else None}</main>
    </>;
}
