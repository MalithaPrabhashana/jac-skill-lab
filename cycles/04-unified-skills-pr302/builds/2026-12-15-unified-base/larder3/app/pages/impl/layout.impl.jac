impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has failed: str = "";

    where: any = useLocation();

    async def load {
        failed = "";
        try {
            who = await signed_in_as();
            ready = True;
        } except RemoteError as e {
            failed = "Larder can't reach its server. Check your connection and try again.";
        }
    }

    async can with entry {
        await load();
    }

    def flip {
        dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
        current: str = document.documentElement.getAttribute("data-theme") or "";
        now = current if current != "" else ("dark" if dark else "light");
        picked = "light" if now == "dark" else "dark";
        document.documentElement.setAttribute("data-theme", picked);
        localStorage.setItem("larder_theme", picked);
    }

    async def leave {
        await sign_out();
        who = "";
    }

    def nav(to: str, label: str) -> JsxElement {
        path = str(where.pathname);
        on = path == to
            or (to != "/" and path.startswith(to))
            or (to == "/recipes" and path.startswith("/recipe/"));
        return <Link to={to} className={"nav-link" + (" on" if on else "")}>{label}</Link>;
    }

    if not ready and failed != "" {
        return <div className="page">
            <div className="alert" role="alert">
                <span>{failed}</span>
                <button className="btn small" onClick={load}>Retry</button>
            </div>
        </div>;
    }
    if not ready {
        return <div className="page">
            <div className="loading" role="status"><span className="spinner" />Loading…</div>
        </div>;
    }
    if who == "" {
        return <>
            <button
                className="theme-toggle floating"
                onClick={flip}
                aria-label="Switch light or dark"
            >◐</button>
            <AuthPanel onDone={load} />
        </>;
    }
    return <>
        <header className="topbar">
            <Link to="/" className="brand"><span className="logo">🥕</span> Larder</Link>
            <nav className="nav">
                {nav("/larder", "Larder")}
                {nav("/recipes", "Recipes")}
                {nav("/import", "Import")}
                {nav("/plan", "Week")}
                {nav("/shopping", "Shopping")}
            </nav>
            <div className="who">
                <button
                    className="theme-toggle"
                    onClick={flip}
                    aria-label="Switch light or dark"
                >◐</button>
                <span className="muted user">{who}</span>
                <button className="btn small ghost" onClick={leave}>Log out</button>
            </div>
        </header>
        <main className="page"><Outlet /></main>
    </>;
}
