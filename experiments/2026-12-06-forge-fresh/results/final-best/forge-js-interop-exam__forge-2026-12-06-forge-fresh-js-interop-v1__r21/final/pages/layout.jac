import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"""
            * { box-sizing: border-box; }
            body { margin: 0; font-family: system-ui, sans-serif; }
            nav { background: #333; color: white; padding: 1rem; }
            nav > div { max-width: 800px; margin: 0 auto; display: flex; justify-content: space-between; align-items: center; }
            a { color: white; text-decoration: none; font-size: 1.2rem; font-weight: bold; }
            nav button { padding: 0.5rem 1rem; background: #555; color: white; border: none; cursor: pointer; border-radius: 4px; }
            main { min-height: 100vh; background: #f5f5f5; }
        """}</style>
        {loggedIn and <nav>
            <div>
                <Link to="/">My Journal</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <main>
            <Outlet/>
        </main>
    </div>
}
