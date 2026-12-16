impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "";
    has menu: bool = False;

    path = useLocation().pathname;

    can with entry {
        kept = __getLocalStorage("larder-theme");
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

    async can with [path] entry {
        menu = False;
        me = await signed_in_as();
        who = me;
        checked = True;
        if me == "" and path != "/login" {
            navigate("/login");
        }
    }

    def flip {
        theme = "light" if theme == "dark" else "dark";
        __setLocalStorage("larder-theme", theme);
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        on = path == to or (to != "/" and path.startswith(to));
        return <Link to={to} className={"nav-link" + (" on" if on else "")}>{label}</Link>;
    }

    signed = who != "";
    return <div className="frame">
        <header className="topbar">
            <Link to="/" className="brand">Larder</Link>
            {<button
                type="button"
                className="btn ghost menu-btn"
                aria-label="Menu"
                aria-expanded={menu}
                onClick={lambda { menu = not menu; }}
            >☰</button>
                if signed
                else None}
            {<nav className={"nav" + (" open" if menu else "")}>
                {tab("/", "Recipes")}
                {tab("/larder", "Larder")}
                {tab("/import", "Import with AI")}
                {tab("/plan", "Week plan")}
            </nav>
                if signed
                else <span className="nav-spacer" />}
            <div className="top-actions">
                <button
                    type="button"
                    className="btn ghost"
                    aria-label="Switch light and dark"
                    title="Switch light and dark"
                    onClick={flip}
                >{"☀" if theme == "dark" else "☾"}</button>
                {<span className="who muted">{who}</span> if signed else None}
                {<button type="button" className="btn ghost" onClick={leave}>Log out</button>
                    if signed
                    else None}
            </div>
        </header>
        <main className="content">
            {<Outlet /> if checked and (signed or path == "/login") else <Loading />}
        </main>
    </div>;
}
