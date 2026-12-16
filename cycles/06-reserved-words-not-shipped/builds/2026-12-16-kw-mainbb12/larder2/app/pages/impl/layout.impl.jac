impl NavLink(to: str, label: str, path: str) -> JsxElement {
    on = path == to or (to != "/" and path.startswith(to));
    return <Link to={to} className={"active" if on else ""}>{label}</Link>;
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "";

    loc = useLocation();
    path: str = loc.pathname;
    open_page = path == "/login";

    async can with [path] entry {
        name = await signed_in_as();
        who = name;
        checked = True;
        if name == "" and path != "/login" {
            navigate("/login");
        }
    }

    can with entry {
        saved = localStorage.getItem("larder-theme");
        if saved == "dark" or saved == "light" {
            theme = saved;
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

    def flip_theme {
        next = "light" if theme == "dark" else "dark";
        localStorage.setItem("larder-theme", next);
        theme = next;
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    ready = checked and (who != "" or open_page);

    return <>
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand">Lar<span>der</span></Link>
                {<nav className="nav" aria-label="Main">
                    <NavLink to="/larder" label="Larder" {path} />
                    <NavLink to="/recipes" label="Recipes" {path} />
                    <NavLink to="/import" label="Import" {path} />
                    <NavLink to="/plan" label="Week plan" {path} />
                    <NavLink to="/shopping" label="Shopping list" {path} />
                </nav>
                    if who != ""
                    else <div className="nav" />}
                <div className="who">
                    <button
                        className="icon"
                        onClick={flip_theme}
                        aria-label={"Switch to light mode" if theme == "dark" else "Switch to dark mode"}
                        title="Light or dark"
                    >{"☀" if theme == "dark" else "☾"}</button>
                    {<>
                        <span className="hide-sm">{who}</span>
                        <button onClick={leave}>Log out</button>
                    </>
                        if who != ""
                        else None}
                </div>
            </div>
        </header>
        <main className="content">
            {<Outlet />
                if ready
                else <div className="loading"><span className="spinner" />Loading…</div>}
        </main>
    </>;
}
