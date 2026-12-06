import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"body { font-family: system-ui; margin: 0; } nav { background: #333; color: white; padding: 1rem; display: flex; justify-content: space-between; } nav a { color: white; text-decoration: none; } nav a:hover { text-decoration: underline; } nav button { background: #666; color: white; border: none; padding: 0.5rem 1rem; cursor: pointer; } nav button:hover { background: #888; } main { max-width: 800px; margin: 2rem auto; padding: 0 1rem; }"}</style>
        {loggedIn and <nav>
            <Link to="/">Bakery Feedback Log</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main>
            <Outlet/>
        </main>
    </div>
}
