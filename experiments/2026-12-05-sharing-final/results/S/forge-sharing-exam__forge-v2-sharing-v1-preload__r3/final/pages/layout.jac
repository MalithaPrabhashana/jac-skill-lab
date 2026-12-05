import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div class="app">
        {loggedIn and <nav class="navbar">
            <div class="nav-brand">🍳 Recipe Box</div>
            <div class="nav-links">
                <Link to="/">My Recipes</Link>
                <button class="logout-btn" onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <main>
            <Outlet/>
        </main>
        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; background: #f5f5f5; }
            .app { min-height: 100vh; }
            .navbar {
                background: #2c3e50;
                color: white;
                padding: 1rem 2rem;
                display: flex;
                justify-content: space-between;
                align-items: center;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }
            .nav-brand { font-size: 1.5rem; font-weight: bold; }
            .nav-links {
                display: flex;
                gap: 2rem;
                align-items: center;
            }
            .nav-links a {
                color: white;
                text-decoration: none;
                transition: opacity 0.2s;
            }
            .nav-links a:hover { opacity: 0.8; }
            .logout-btn {
                background: #e74c3c;
                color: white;
                border: none;
                padding: 0.5rem 1rem;
                border-radius: 4px;
                cursor: pointer;
                transition: background 0.2s;
            }
            .logout-btn:hover { background: #c0392b; }
            main {
                max-width: 1200px;
                margin: 0 auto;
                padding: 2rem;
            }
        """}</style>
    </div>
}
