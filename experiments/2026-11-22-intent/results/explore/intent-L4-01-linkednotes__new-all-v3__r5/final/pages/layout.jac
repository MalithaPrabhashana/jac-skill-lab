import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div className="app-shell">
        {loggedIn and <header className="app-header">
            <Link to="/" className="brand">LinkedNotes</Link>
            <nav className="app-nav">
                <Link to="/">Notes</Link>
                <Link to="/ask">Ask AI</Link>
            </nav>
            <button className="logout-btn" onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>
                Log out
            </button>
        </header>}
        <main className="app-main">
            <Outlet/>
        </main>
    </div>
}
