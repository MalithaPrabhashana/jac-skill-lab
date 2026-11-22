import from "@jac/runtime" { Outlet, Link, useNavigate, jacIsLoggedIn, jacLogout }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    <div className="app-shell">
        <header className="topbar">
            <Link to="/" className="brand">LinkedNotes</Link>
            {if jacIsLoggedIn() {
                <nav className="nav-links">
                    <Link to="/notes">Notes</Link>
                    <Link to="/ask">Ask AI</Link>
                    <button className="link-button" onClick={handleLogout}>Log out</button>
                </nav>
            } else {
                <nav className="nav-links">
                    <Link to="/login">Log in</Link>
                    <Link to="/signup">Sign up</Link>
                </nav>
            }}
        </header>
        <main className="app-main">
            <Outlet />
        </main>
    </div>
}
