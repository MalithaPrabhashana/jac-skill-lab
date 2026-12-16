impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    path = useLocation().pathname;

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

    async def leave {
        await sign_out();
        who = "";
        navigate("/login");
    }

    def current(to: str) -> str {
        if to == "/" {
            return "nav-link active" if path == "/" else "nav-link";
        }
        return "nav-link active" if path.startswith(to) else "nav-link";
    }

    gate = ready and (who != "" or path == "/login");
    return <div className="shell">
        <header className="topbar">
            <Link to="/" className="brand"><span
                    className="brand-mark"
                    aria-hidden="true"
                >◐</span> Larder</Link>
            {<nav className="nav" aria-label="Sections">
                {[
                    <Link key={s[0]} to={s[0]} className={current(s[2])}>{s[1]}</Link>
                    for s in SECTIONS
                ]}
            </nav>
                if who != ""
                else None}
            <div className="topbar-end">
                <ThemeToggle />
                {<span className="who" title="Signed in">{who}</span> if who != "" else None}
                {<button
                    type="button"
                    className="btn btn-ghost btn-small"
                    onClick={leave}
                >Log out</button>
                    if who != ""
                    else None}
            </div>
        </header>
        <main className="content">{<Outlet /> if gate else <Spinner />}</main>
    </div>;
}
