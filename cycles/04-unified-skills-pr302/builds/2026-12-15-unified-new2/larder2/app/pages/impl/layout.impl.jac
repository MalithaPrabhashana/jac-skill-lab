impl Tab(to: str, label: str, path: str) -> JsxElement {
    on = path == to
        or (to != "/" and path.startswith(to))
        or (to == "/" and path.startswith("/recipe"));
    return <Link to={to} className={"tab active" if on else "tab"}>{label}</Link>;
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "";
    has menu: bool = False;

    place = useLocation();
    path: str = place.pathname;
    public = path == "/login";

    async can with [path] entry {
        me = await signed_in_as();
        who = me;
        menu = False;
        if me == "" and path != "/login" {
            navigate("/login");
        } elif me != "" and path == "/login" {
            navigate("/");
        }
        checked = True;
    }

    can with entry {
        kept = localStorage.getItem("larder-theme");
        start = "light";
        if kept == "dark" or kept == "light" {
            start = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            start = "dark";
        }
        theme = start;
    }

    can with [theme] entry {
        if theme != "" {
            document.documentElement.setAttribute("data-theme", theme);
        }
    }

    def flip {
        next = "light" if theme == "dark" else "dark";
        localStorage.setItem("larder-theme", next);
        theme = next;
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    return <div className="frame">
        <header className="topbar">
            <Link to="/" className="brand"><span className="brand-mark">L</span>Larder</Link>
            {<button
                className="ghost icon menu-button"
                aria-label="Menu"
                onClick={lambda { menu = not menu; }}
            >☰</button>
                if who != ""
                else None}
            {<nav className={"tabs open" if menu else "tabs"}>
                <Tab to="/" label="Recipes" path={path} />
                <Tab to="/larder" label="Larder" path={path} />
                <Tab to="/import" label="Import" path={path} />
                <Tab to="/plan" label="Week plan" path={path} />
                <Tab to="/shopping" label="Shopping list" path={path} />
            </nav>
                if who != ""
                else None}
            <div className="topbar-end">
                <button
                    className="ghost icon"
                    onClick={flip}
                    title="Switch light and dark"
                    aria-label="Switch light and dark"
                >{"☀" if theme == "dark" else "☾"}</button>
                {<span className="who">{who}</span> if who != "" else None}
                {<button className="ghost" onClick={leave}>Log out</button> if who != "" else None}
            </div>
        </header>
        <main className="content">
            {<Outlet /> if checked and (who != "" or public) else <p className="muted">Loading…</p>}
        </main>
    </div>;
}
