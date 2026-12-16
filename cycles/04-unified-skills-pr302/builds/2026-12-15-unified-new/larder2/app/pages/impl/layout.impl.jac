impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "";

    loc = useLocation();
    path: str = loc.pathname;

    async can with [path] entry {
        me = await signed_in_as();
        who = me;
        ready = True;
        if me == "" and path != "/login" {
            window.sessionStorage.setItem("larder-next", path);
            navigate("/login");
        } elif me != "" and path == "/login" {
            navigate("/");
        }
    }

    can with entry {
        kept = window.localStorage.getItem("larder-theme");
        if kept == "dark" or kept == "light" {
            theme = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            theme = "dark";
        } else {
            theme = "light";
        }
    }

    can with [theme] entry {
        if theme != "" {
            document.documentElement.setAttribute("data-theme", theme);
        }
    }

    def flip {
        nxt = "light" if theme == "dark" else "dark";
        window.localStorage.setItem("larder-theme", nxt);
        theme = nxt;
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        current = path == to
            or path.startswith(to + "/")
            or (to == "/recipes" and path.startswith("/recipe/"));
        return <Link to={to} className={"tab" + (" active" if current else "")}>{label}</Link>;
    }

    signed = who != "";

    return <div className="frame">
        <header className="topbar">
            <Link to="/" className="brand">
                <span className="brand-mark" aria-hidden="true">◐</span>
                <span>Larder</span>
            </Link>
            {<nav className="tabs" aria-label="Main">
                {tab("/larder", "Larder")}
                {tab("/recipes", "Recipes")}
                {tab("/paste", "Import")}
                {tab("/plan", "Week plan")}
                {tab("/shopping", "Shopping list")}
            </nav>
                if signed
                else None}
            <div className="topbar-end">
                <button
                    type="button"
                    className="btn ghost icon"
                    onClick={flip}
                    aria-label="Switch light or dark mode"
                    title="Switch light or dark mode"
                >{"☀" if theme == "dark" else "☾"}</button>
                {<span className="who" title="Signed in">{who}</span> if signed else None}
                {<button type="button" className="btn ghost" onClick={leave}>Sign out</button>
                    if signed
                    else None}
            </div>
        </header>
        <main className="content">
            {<Outlet />
                if ready and (signed or path == "/login")
                else <div className="boot">
                    <span className="spinner" aria-hidden="true"></span>
                </div>}
        </main>
    </div>;
}
