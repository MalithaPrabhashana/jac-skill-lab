import from "@jac/runtime" { Outlet, Link, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    useLocation();
    nav = useNavigate();
    loggedIn = jacIsLoggedIn();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    <div className="app-shell">
        <header className="app-header">
            <Link to="/" className="brand">LinkedNotes</Link>
            <nav className="nav-links">
                {if loggedIn {
                    <>
                        <Link to="/notes">My Notes</Link>
                        <button className="link-button" onClick={handleLogout}>Log out</button>
                    </>
                }}
                {if not loggedIn {
                    <>
                        <Link to="/login">Log in</Link>
                        <Link to="/signup">Sign up</Link>
                    </>
                }}
            </nav>
        </header>
        <main className="app-main">
            <Outlet />
        </main>
    </div>
}
