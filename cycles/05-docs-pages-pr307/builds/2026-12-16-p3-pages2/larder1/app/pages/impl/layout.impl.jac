impl NavItem(to: str, label: str, path: str) -> JsxElement {
    on = path == to
        or path.startswith(to + "/")
        or (to == "/recipes" and (path.startswith("/recipe/") or path == "/paste"));
    return <Link to={to} className={"active" if on else ""} aria-current={"page" if on else None}>
        {label}
    </Link>;
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;

    path = useLocation().pathname;

    async can with [path] entry {
        name = await signed_in_as();
        who = name;
        checked = True;
        if name == "" and path != "/login" {
            navigate("/login");
        }
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    if path == "/login" {
        return <Outlet />;
    }
    if not checked or who == "" {
        return <div className="auth"><Loading /></div>;
    }
    return <>
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand"><span
                        className="brand-mark"
                        aria-hidden="true"
                    >L</span>Larder</Link>
                <nav className="nav" aria-label="Main">
                    <NavItem to="/recipes" label="Recipes" path={path} />
                    <NavItem to="/larder" label="Larder" path={path} />
                    <NavItem to="/plan" label="Week plan" path={path} />
                </nav>
                <div className="who">
                    <span>{who}</span>
                    <ThemeToggle />
                    <button className="small" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="main"><Outlet /></main>
    </>;
}
