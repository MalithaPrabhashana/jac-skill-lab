import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"""
            body { font-family: sans-serif; margin: 0; }
            nav { padding: 15px 20px; border-bottom: 1px solid #ccc; display: flex; gap: 20px; align-items: center; }
            nav button { padding: 8px 16px; background: #ff4444; color: white; border: none; border-radius: 4px; cursor: pointer; }
            nav button:hover { background: #cc0000; }
        """}</style>
        {loggedIn and <nav>
            <Link to="/">Workout Log</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
