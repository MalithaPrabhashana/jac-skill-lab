import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div class="app-container">
        {loggedIn and <nav class="header">
            <h1>Team Inbox</h1>
            <div class="nav-actions">
                <Link to="/">Messages</Link>
                <button class="logout-btn" onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <main class="content">
            <Outlet/>
        </main>
        <style>{"""
            * { box-sizing: border-box; }
            body { margin: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; background: #f5f5f5; }
            .app-container { display: flex; flex-direction: column; min-height: 100vh; }
            .header { background: #fff; border-bottom: 1px solid #e0e0e0; padding: 1rem; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .header h1 { margin: 0; font-size: 1.5rem; }
            .nav-actions { display: flex; gap: 1rem; align-items: center; }
            .nav-actions a { color: #0066cc; text-decoration: none; }
            .logout-btn { background: #0066cc; color: white; border: none; padding: 0.5rem 1rem; border-radius: 4px; cursor: pointer; }
            .logout-btn:hover { background: #0052a3; }
            .content { flex: 1; padding: 1rem; max-width: 1200px; margin: 0 auto; width: 100%; }
        """}</style>
    </div>
}
