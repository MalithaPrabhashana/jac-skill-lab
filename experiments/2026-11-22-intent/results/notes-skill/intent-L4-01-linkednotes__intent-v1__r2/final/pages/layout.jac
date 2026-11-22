import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{maxWidth: "720px", margin: "0 auto", padding: "16px", fontFamily: "sans-serif"}}>
        {loggedIn and <nav style={{display: "flex", gap: "16px", marginBottom: "24px", borderBottom: "1px solid #ddd", paddingBottom: "12px"}}>
            <Link to="/">My Notes</Link>
            <Link to="/ask">Ask AI</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{marginLeft: "auto"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
