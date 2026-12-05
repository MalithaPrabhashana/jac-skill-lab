import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav className="navbar">
            <div className="navbar-content">
                <Link to="/" className="navbar-brand">📖 Recipe Box</Link>
                <div className="navbar-links">
                    <Link to="/">My Recipes</Link>
                    <Link to="/shared">Shared with Me</Link>
                </div>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} className="btn-logout">Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
