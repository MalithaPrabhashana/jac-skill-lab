import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "20px", borderBottom: "1px solid #ccc" }}>
            <Link to="/" style={{ marginRight: "20px", textDecoration: "none", color: "#0066cc" }}>Journal</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ padding: "8px 12px", cursor: "pointer" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
