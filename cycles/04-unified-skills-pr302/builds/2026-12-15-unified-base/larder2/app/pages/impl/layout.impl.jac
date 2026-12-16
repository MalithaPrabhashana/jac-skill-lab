impl is_here(path: str, to: str) -> bool {
    if to == "/" {
        return path == "/";
    }
    return path == to
        or path.startswith(to + "/")
        or (to == "/recipes" and path.startswith("/recipe/"));
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "light";

    loc = useLocation();
    path: str = loc.pathname;

    can with entry {
        kept = localStorage.getItem("larder-theme");
        start = "light";
        if kept == "dark" or kept == "light" {
            start = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            start = "dark";
        }
        theme = start;
        apply_theme(start);
    }

    async can with [path] entry {
        name = await signed_in_as();
        who = name;
        checked = True;
        if name == "" and path != "/login" {
            navigate("/login");
        } elif name != "" and path == "/login" {
            navigate("/");
        }
    }

    def flip {
        next = "light" if theme == "dark" else "dark";
        theme = next;
        localStorage.setItem("larder-theme", next);
        apply_theme(next);
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    return <div>
        <header className="topbar">
            <Link to="/" className="brand"><span className="brand-mark">L</span>Larder</Link>
            {<nav className="nav">
                {[
                    <Link key={l[0]} to={l[0]} className={"active" if is_here(path, l[0]) else ""}>
                        {l[1]}
                    </Link>
                    for l in LINKS
                ]}
            </nav>
                if who != ""
                else <div className="nav" />}
            <div className="userbox">
                <button
                    className="ghost theme-toggle"
                    onClick={flip}
                    title="Switch light or dark mode"
                    aria-label="Switch light or dark mode"
                >{"☀️" if theme == "dark" else "🌙"}</button>
                {<span>{who}</span> if who != "" else None}
                {<button className="small" onClick={leave}>Log out</button> if who != "" else None}
            </div>
        </header>
        <main className="content">
            {<Outlet /> if checked and (who != "" or path == "/login") else <Loading />}
        </main>
    </div>;
}
