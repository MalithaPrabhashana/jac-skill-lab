impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "light";

    loc = useLocation();
    path = loc.pathname;
    open = path == "/login";

    can with entry {
        kept = localStorage.getItem("larder-theme");
        start = "light";
        if kept == "dark" or kept == "light" {
            start = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            start = "dark";
        }
        document.documentElement.setAttribute("data-theme", start);
        theme = start;
    }

    async can with [path] entry {
        name = await signed_in_name();
        who = name;
        ready = True;
        if name == "" and path != "/login" {
            navigate("/login");
        } elif name != "" and path == "/login" {
            navigate("/");
        }
    }

    def flip {
        next = "light" if theme == "dark" else "dark";
        localStorage.setItem("larder-theme", next);
        document.documentElement.setAttribute("data-theme", next);
        theme = next;
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def is_on(to: str) -> bool {
        if to == "/" {
            return path == "/";
        }
        return path == to
            or path.startsWith(to + "/")
            or (to == "/recipes" and path.startsWith("/recipe/"));
    }

    return <>
        <header className="topbar">
            <div className="topbar-inner">
                <Link className="brand" to="/">Lar<span>der</span></Link>
                {<nav className="nav">
                    {[
                        <Link key={l[0]} to={l[0]} className={"active" if is_on(l[0]) else ""}>
                            {l[1]}
                        </Link>
                        for l in LINKS
                    ]}
                </nav>
                    if who != ""
                    else <div className="spacer" />}
                <div className="who">
                    <button
                        className="ghost small"
                        onClick={flip}
                        aria-label="Switch light and dark mode"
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
        <main className="page">
            {<Outlet />
                if ready and (who != "" or open)
                else <div className="loading">
                    <span className="spinner" />
                    <span>Loading…</span>
                </div>}
        </main>
    </>;
}
