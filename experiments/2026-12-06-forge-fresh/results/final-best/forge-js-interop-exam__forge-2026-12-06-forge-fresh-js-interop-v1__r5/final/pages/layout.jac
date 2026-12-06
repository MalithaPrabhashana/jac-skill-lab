import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div class="layout">
        {loggedIn and <nav class="header">
            <h1>📔 My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <Outlet/>
        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: system-ui, -apple-system, sans-serif; background: #f5f5f5; }
            .layout { min-height: 100vh; }
            .header { background: white; padding: 1rem 2rem; border-bottom: 1px solid #e0e0e0; display: flex; justify-content: space-between; align-items: center; }
            .header h1 { font-size: 1.5rem; }
            .header button { padding: 0.5rem 1rem; background: #ff6b6b; color: white; border: none; border-radius: 4px; cursor: pointer; }
            .header button:hover { background: #ff5252; }
            .container { max-width: 800px; margin: 0 auto; padding: 2rem 1rem; }
            textarea { font-family: system-ui, -apple-system, sans-serif; width: 100%; padding: 1rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; }
            button { padding: 0.75rem 1.5rem; background: #4a90e2; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; }
            button:hover { background: #357abd; }
            .error { color: #d32f2f; padding: 1rem; background: #ffebee; border-radius: 4px; margin-bottom: 1rem; }
            .entry { background: white; padding: 1.5rem; margin: 1rem 0; border-radius: 4px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
            .entry-header { display: flex; justify-content: space-between; align-items: start; margin-bottom: 1rem; }
            .entry-date { color: #999; font-size: 0.9rem; }
            .entry-delete { background: #ff6b6b; padding: 0.5rem 1rem; font-size: 0.9rem; }
            .entry-delete:hover { background: #ff5252; }
            .entry p { line-height: 1.6; color: #333; white-space: pre-wrap; }
        """}</style>
    </div>
}
