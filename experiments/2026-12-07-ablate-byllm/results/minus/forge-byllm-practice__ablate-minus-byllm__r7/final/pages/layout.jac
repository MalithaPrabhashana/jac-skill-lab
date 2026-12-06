import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: system-ui, sans-serif; background: #f5f5f5; }
            nav {
                background: #333;
                color: white;
                padding: 1rem;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            nav a { color: white; text-decoration: none; font-weight: bold; }
            nav a:hover { text-decoration: underline; }
            nav button {
                background: #e74c3c;
                color: white;
                border: none;
                padding: 0.5rem 1rem;
                cursor: pointer;
                border-radius: 4px;
            }
            nav button:hover { background: #c0392b; }
            main { max-width: 800px; margin: 2rem auto; padding: 0 1rem; }
        """}</style>
        {loggedIn and <nav>
            <div>Briefly</div>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main>
            <Outlet/>
        </main>
    </div>
}
