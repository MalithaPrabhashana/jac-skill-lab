import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"body { font-family: system-ui, sans-serif; margin: 0; } nav { background: #f5f5f5; padding: 1rem; border-bottom: 1px solid #ddd; display: flex; justify-content: space-between; align-items: center; } nav a { margin-right: 1rem; text-decoration: none; color: #0066cc; } nav a:hover { text-decoration: underline; } nav button { background: none; border: none; color: #0066cc; cursor: pointer; font-size: 1rem; } nav button:hover { text-decoration: underline; } main { max-width: 800px; margin: 2rem auto; padding: 0 1rem; }"}</style>
        {loggedIn and <nav>
            <div>
                <Link to="/">Feedback Log</Link>
            </div>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main>
            <Outlet/>
        </main>
    </div>
}
