impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "";

    location = useLocation();
    path = location.pathname;
    open_paths = ["/login"];

    async can with [path] entry {
        name = await signed_in_as();
        who = name;
        checked = True;
        if name == "" and path not in open_paths {
            navigate("/login");
        }
    }

    can with entry {
        kept = localStorage.getItem("larder-theme");
        if kept == "dark" or kept == "light" {
            theme = kept;
            document.documentElement.dataset.theme = kept;
        }
    }

    def flip {
        dark_now = document.documentElement.dataset.theme == "dark"
            or (
                document.documentElement.dataset.theme != "light"
                and window.matchMedia("(prefers-color-scheme: dark)").matches
            );
        next = "light" if dark_now else "dark";
        localStorage.setItem("larder-theme", next);
        document.documentElement.dataset.theme = next;
        theme = next;
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def tab(to: str, label: str) -> JsxElement {
        on = path == to or (to != "/" and path.startswith(to));
        return <Link to={to} className={"tab" + (" on" if on else "")}>{label}</Link>;
    }

    signed = who != "";
    return <div className="frame">
        <header className="topbar">
            <Link to="/" className="brand"><span className="logo">◐</span> Larder</Link>
            {<nav className="tabs">
                {tab("/recipes", "Recipes")}
                {tab("/ingredients", "Larder")}
                {tab("/import", "Paste a recipe")}
                {tab("/plan", "Week plan")}
                {tab("/shopping", "Shopping list")}
            </nav>
                if signed
                else None}
            <div className="bar-end">
                <button className="btn ghost icon" title="Switch light or dark" onClick={flip}>
                    {"☾" if theme != "dark" else "☀"}
                </button>
                {<span className="who">{who}</span> if signed else None}
                {<button className="btn ghost" onClick={leave}>Log out</button> if signed else None}
            </div>
        </header>
        <main className="content">
            {<Outlet />
                if checked and (signed or path in open_paths)
                else <div className="loading"><span className="spinner" />Loading…</div>}
        </main>
    </div>;
}
