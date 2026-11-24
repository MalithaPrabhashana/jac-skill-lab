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
            .shell { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; background: #f3f2ef; min-height: 100vh; color: #1d2226; }
            .topnav { display: flex; align-items: center; gap: 20px; padding: 12px 24px; background: #ffffff; border-bottom: 1px solid #dfdfdf; position: sticky; top: 0; }
            .topnav a { color: #1d2226; text-decoration: none; font-weight: 500; }
            .topnav a.brand { font-weight: 800; color: #0a66c2; font-size: 18px; margin-right: 12px; }
            .topnav a:hover { color: #0a66c2; }
            .link-btn { margin-left: auto; background: none; border: 1px solid #0a66c2; color: #0a66c2; border-radius: 16px; padding: 6px 16px; cursor: pointer; font-weight: 600; }
            .link-btn:hover { background: #eaf2fb; }
            .content { max-width: 880px; margin: 24px auto; padding: 0 16px 48px; }
            .card { background: #fff; border: 1px solid #dfdfdf; border-radius: 8px; padding: 16px 20px; margin-bottom: 16px; }
            .card h2, .card h3 { margin-top: 0; }
            input, textarea, select { font-family: inherit; font-size: 14px; padding: 8px 10px; border: 1px solid #c7c7c7; border-radius: 6px; width: 100%; margin-bottom: 10px; }
            label { font-size: 13px; font-weight: 600; color: #555; display: block; margin-bottom: 2px; }
            .btn { background: #0a66c2; color: #fff; border: none; border-radius: 16px; padding: 8px 20px; font-weight: 600; cursor: pointer; font-size: 14px; }
            .btn:hover { background: #084d93; }
            .btn-secondary { background: #fff; color: #0a66c2; border: 1px solid #0a66c2; }
            .btn-secondary:hover { background: #eaf2fb; }
            .error { color: #c0392b; font-size: 13px; }
            .muted { color: #666; font-size: 13px; }
            .person-row { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; border-bottom: 1px solid #efefef; }
            .person-row:last-child { border-bottom: none; }
            .person-name { font-weight: 600; }
            .avatar { width: 40px; height: 40px; border-radius: 50%; background: #0a66c2; color: #fff; display: flex; align-items: center; justify-content: center; font-weight: 700; margin-right: 12px; flex-shrink: 0; }
            .row-flex { display: flex; align-items: center; }
            .row-between { justify-content: space-between; }
            .pill { display: inline-block; background: #eef3f8; color: #0a66c2; border-radius: 12px; padding: 2px 10px; font-size: 12px; margin: 2px 4px 2px 0; }
            .post { border-bottom: 1px solid #efefef; padding: 12px 0; }
            .post:last-child { border-bottom: none; }
            .post-author { font-weight: 600; }
            .post-text { margin: 4px 0 0; white-space: pre-wrap; }
            .score { font-size: 28px; font-weight: 800; color: #0a66c2; }
            a.plain { color: inherit; text-decoration: none; }
            a.plain:hover .person-name { color: #0a66c2; }
        """}</style>
        {loggedIn and <nav className="topnav">
            <Link to="/" className="brand">ProNet</Link>
            <Link to="/">People</Link>
            <Link to="/jobs">Jobs</Link>
            <Link to="/ask">Ask AI</Link>
            <button className="link-btn" onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main className="content">
            <Outlet/>
        </main>
    </div>
}
