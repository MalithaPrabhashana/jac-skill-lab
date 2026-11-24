import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

glob SITE_CSS: str = """
body { margin: 0; background: #f4f6f8; color: #1a1a1a; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; }
.shell { min-height: 100vh; }
.topbar { display: flex; align-items: center; gap: 24px; padding: 12px 24px; background: #0a66c2; color: #fff; }
.topbar a { color: #fff; text-decoration: none; font-weight: 600; }
.topbar nav { display: flex; gap: 16px; flex: 1; }
.topbar nav a { font-weight: 500; opacity: 0.9; }
.topbar nav a:hover { opacity: 1; text-decoration: underline; }
.topbar button { background: rgba(255,255,255,0.15); color: #fff; border: 1px solid rgba(255,255,255,0.4); border-radius: 4px; padding: 6px 12px; cursor: pointer; }
main { max-width: 760px; margin: 0 auto; padding: 24px 16px 64px; }
h1 { font-size: 22px; margin-bottom: 4px; }
h2 { font-size: 16px; margin-top: 28px; color: #0a66c2; }
h3 { margin: 0 0 4px; }
form { display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0; }
input, textarea, select { font-size: 14px; padding: 8px 10px; border: 1px solid #c9ccd1; border-radius: 4px; flex: 1 1 160px; font-family: inherit; }
textarea { width: 100%; min-height: 70px; flex-basis: 100%; }
button { font-size: 14px; padding: 8px 16px; border-radius: 4px; border: 1px solid #0a66c2; background: #0a66c2; color: #fff; cursor: pointer; }
button:hover { background: #004182; }
button[disabled] { opacity: 0.6; cursor: default; }
button[type=button] { background: #fff; color: #0a66c2; }
ul { list-style: none; padding: 0; margin: 8px 0; }
li { padding: 10px 12px; margin-bottom: 6px; background: #fff; border: 1px solid #e3e6e8; border-radius: 6px; display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
li a { color: #0a66c2; font-weight: 600; text-decoration: none; }
.error { color: #b00020; font-size: 13px; }
.auth-page { max-width: 360px; margin: 80px auto; background: #fff; padding: 32px; border-radius: 8px; box-shadow: 0 1px 6px rgba(0,0,0,0.1); text-align: center; }
.auth-page input { flex-basis: 100%; }
.auth-actions { display: flex; gap: 8px; width: 100%; }
.auth-actions button { flex: 1; }
.job-card, .profile-card { background: #fff; border: 1px solid #e3e6e8; border-radius: 8px; padding: 16px; margin-bottom: 14px; }
.rating { margin-top: 10px; padding: 10px; background: #eef6ff; border-radius: 6px; }
.answer { margin-top: 16px; padding: 14px; background: #fff; border: 1px solid #e3e6e8; border-radius: 8px; white-space: pre-wrap; }
""";

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div className="shell">
        <style>{SITE_CSS}</style>
        {loggedIn and <header className="topbar">
            <Link to="/">ProNet</Link>
            <nav>
                <Link to="/">People</Link>
                <Link to="/jobs">Jobs</Link>
                <Link to="/ask">Ask AI</Link>
            </nav>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </header>}
        <main>
            <Outlet/>
        </main>
    </div>
}
