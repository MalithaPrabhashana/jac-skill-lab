import from "@jac/runtime" { Outlet, Link, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub RootLayout -> JsxLayout {
    location = useLocation();
    nav = useNavigate();
    loggedIn = jacIsLoggedIn();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div className="app-shell">
        <header className="topnav">
            <Link to="/" className="topnav-brand">LinkedNotes</Link>
            {if loggedIn {
                <nav className="topnav-links">
                    <Link to="/notes">Notes</Link>
                    <Link to="/ask">Ask AI</Link>
                    <button className="btn btn-link" onClick={doLogout}>Log out</button>
                </nav>
            } else {
                <nav className="topnav-links">
                    <Link to="/login">Log in</Link>
                    <Link to="/signup">Sign up</Link>
                </nav>
            }}
        </header>
        <div className="container" key={location.pathname}>
            <Outlet />
        </div>
    </div>
}
