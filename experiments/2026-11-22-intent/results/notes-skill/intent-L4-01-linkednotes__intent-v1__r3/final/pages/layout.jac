import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div className="shell">
        <style>{"""
            * { box-sizing: border-box; }
            body { margin: 0; }
            .shell { font-family: system-ui, sans-serif; color: #1d1d1f; background: #f7f7f8; min-height: 100vh; }
            .topnav { display: flex; align-items: center; gap: 16px; padding: 12px 24px; background: #ffffff; border-bottom: 1px solid #e3e3e6; }
            .topnav a { color: #2b4fff; text-decoration: none; font-weight: 600; }
            .topnav button { margin-left: auto; }
            main { max-width: 800px; margin: 0 auto; padding: 24px; }
            .auth-page { max-width: 360px; margin: 80px auto; padding: 24px; background: #fff; border-radius: 12px; box-shadow: 0 1px 4px rgba(0,0,0,0.08); font-family: system-ui, sans-serif; }
            input, textarea { display: block; width: 100%; margin-bottom: 10px; padding: 8px 10px; border: 1px solid #ccc; border-radius: 6px; font-size: 14px; }
            textarea { min-height: 90px; resize: vertical; }
            button { padding: 7px 14px; border-radius: 6px; border: 1px solid #ccc; background: #fff; cursor: pointer; font-size: 14px; }
            button:hover { background: #f1f1f3; }
            button.primary { background: #2b4fff; color: #fff; border-color: #2b4fff; }
            button.primary:hover { background: #1f3dd6; }
            button.danger { color: #c62828; }
            .card { background: #fff; border: 1px solid #e3e3e6; border-radius: 10px; padding: 16px; margin-bottom: 14px; }
            .note-row { display: flex; justify-content: space-between; align-items: baseline; gap: 12px; }
            .note-row h3 { margin: 0 0 4px 0; }
            .snippet { color: #555; margin: 4px 0 0 0; }
            .muted { color: #888; font-size: 13px; }
            .error { color: #c62828; }
            .related-group { margin-top: 10px; }
            .related-group h4 { margin: 0 0 6px 0; font-size: 13px; color: #666; text-transform: uppercase; letter-spacing: 0.04em; }
            .chip-list { display: flex; flex-wrap: wrap; gap: 8px; }
            .chip { display: inline-flex; align-items: center; gap: 6px; background: #eef0ff; border-radius: 16px; padding: 4px 10px; font-size: 13px; }
            .chip a { color: #2b4fff; text-decoration: none; }
            .summary-box { background: #fffbe6; border: 1px solid #f0e2a3; border-radius: 8px; padding: 10px 12px; margin-top: 10px; white-space: pre-wrap; }
            .answer-box { background: #eef7ff; border: 1px solid #bcdcfa; border-radius: 8px; padding: 12px; margin-top: 16px; white-space: pre-wrap; }
            .row { display: flex; gap: 8px; align-items: center; }
            .link-select { flex: 1; }
        """}</style>
        {loggedIn and <nav className="topnav">
            <Link to="/">My Notes</Link>
            <Link to="/ask">Ask AI</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main>
            <Outlet/>
        </main>
    </div>
}
