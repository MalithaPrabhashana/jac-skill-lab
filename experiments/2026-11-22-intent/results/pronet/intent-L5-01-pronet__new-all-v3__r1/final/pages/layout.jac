import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div className="shell">
        {loggedIn and <nav className="topnav">
            <Link to="/" className="brand">ProNet</Link>
            <Link to="/">People</Link>
            <Link to="/jobs">Jobs</Link>
            <Link to="/ask">Ask AI</Link>
            <button className="logout" onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main className="content">
            <Outlet/>
        </main>
    </div>
}
