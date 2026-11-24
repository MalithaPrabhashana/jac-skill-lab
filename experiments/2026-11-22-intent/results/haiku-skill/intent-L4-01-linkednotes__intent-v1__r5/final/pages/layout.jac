import from "@jac/runtime" {
    Link, Outlet, useLocation, jacIsLoggedIn, jacLogout
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div className="app">
        <header className="header">
            <div className="header-content">
                <h1 className="title">📝 Linked Notes</h1>
                {loggedIn and <button className="logout-btn" onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    window.location.href = "/login";
                }}>Log out</button>}
            </div>
        </header>
        <main className="main">
            <Outlet/>
        </main>
        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif; }
            .app { min-height: 100vh; background: #f5f5f5; }
            .header { background: white; border-bottom: 1px solid #ddd; padding: 1rem; }
            .header-content { max-width: 1200px; margin: 0 auto; display: flex; justify-content: space-between; align-items: center; }
            .title { margin: 0; font-size: 1.5rem; }
            .logout-btn { padding: 0.5rem 1rem; background: #f44336; color: white; border: none; border-radius: 4px; cursor: pointer; }
            .main { max-width: 1200px; margin: 0 auto; padding: 2rem 1rem; }
            button { font-size: 1rem; }
            input, textarea, select { font-family: inherit; }
            a { color: #2196F3; text-decoration: none; }
            a:hover { text-decoration: underline; }
        """}</style>
    </div>
}
