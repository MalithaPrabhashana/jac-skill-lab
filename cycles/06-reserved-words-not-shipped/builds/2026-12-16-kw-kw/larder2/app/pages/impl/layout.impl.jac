impl nav_class(path: str, prefix: str) -> str {
    if prefix == "/" {
        return "active" if path == "/" or path.startswith("/recipe") else "";
    }
    return "active" if path.startswith(prefix) else "";
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "light";

    place: any = useLocation();
    path: str = place.pathname;

    can with entry {
        first = saved_theme();
        theme = first;
        show_theme(first, False);
    }

    async can with [path] entry {
        me = await signed_in_as();
        who = me;
        checked = True;
        if me == "" and path != "/login" {
            navigate("/login");
        } elif me != "" and path == "/login" {
            navigate("/");
        }
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def flip {
        next_theme = "dark" if theme == "light" else "light";
        theme = next_theme;
        show_theme(next_theme, True);
    }

    switcher = <button
        type="button"
        className="ghost"
        onClick={flip}
        aria-label={"Switch to " + ("light" if theme == "dark" else "dark") + " mode"}
    >{"☀️ Light" if theme == "dark" else "🌙 Dark"}</button>;

    if path == "/login" {
        return <div className="shell">
            <div
                className="no-print"
                style={{"position": "absolute", "top": "0.75rem", "right": "1rem"}}
            >{switcher}</div>
            <Outlet />
        </div>;
    }
    if not checked or who == "" {
        return <div className="auth-wrap"><Loading text="Opening your larder…" /></div>;
    }
    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand"><span
                        className="brand-mark"
                        aria-hidden="true"
                    >L</span>Larder</Link>
                <nav className="nav" aria-label="Main">
                    <Link to="/" className={nav_class(path, "/")}>Recipes</Link>
                    <Link to="/larder" className={nav_class(path, "/larder")}>Larder</Link>
                    <Link to="/import" className={nav_class(path, "/import")}>Import</Link>
                    <Link to="/plan" className={nav_class(path, "/plan")}>Week plan</Link>
                    <Link
                        to="/shopping"
                        className={nav_class(path, "/shopping")}
                    >Shopping list</Link>
                </nav>
                <div className="topbar-tools">
                    {switcher}
                    <span className="small" title="Signed in">{who}</span>
                    <button type="button" className="secondary" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="content"><Outlet /></main>
    </div>;
}
