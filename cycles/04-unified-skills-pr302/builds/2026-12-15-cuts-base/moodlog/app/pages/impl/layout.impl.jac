impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    where: any = useLocation();
    path: str = where.pathname;

    async can with [path] entry {
        me: str = await signed_in_as();
        who = me;
        ready = True;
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

    return <div className="shell">
        <header className="bar">
            <Link to="/" className="brand">Moodlog</Link>
            {<nav className="who">
                <Link to="/new" className="button primary">New entry</Link>
                <span className="user">@{who}</span>
                <button type="button" onClick={leave}>Log out</button>
            </nav>
                if who != ""
                else None}
        </header>
        <main>
            {<Outlet />
                if ready and (who != "" or path == "/login")
                else <p className="muted">Loading…</p>}
        </main>
    </div>;
}
