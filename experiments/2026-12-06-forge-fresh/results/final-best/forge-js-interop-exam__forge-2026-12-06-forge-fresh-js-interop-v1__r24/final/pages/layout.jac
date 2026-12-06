import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"""
            body { font-family: system-ui; margin: 0; }
            .container { max-width: 800px; margin: 0 auto; padding: 20px; }
            .header { margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #ccc; }
            .header a { text-decoration: none; margin-right: 20px; }
            .logout-btn { background: #f44336; color: white; border: none; padding: 8px 16px; border-radius: 4px; cursor: pointer; }
            .logout-btn:hover { background: #d32f2f; }
        """}</style>
        <div className="container">
            {loggedIn and <nav className="header">
                <Link to="/">📔 My Journal</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} className="logout-btn">
                    Log out
                </button>
            </nav>}
            <Outlet/>
        </div>
    </div>
}
