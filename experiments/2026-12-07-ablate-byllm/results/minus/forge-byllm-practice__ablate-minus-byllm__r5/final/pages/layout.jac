import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, -apple-system, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <Link to="/" style={{ marginRight: "15px", textDecoration: "none", color: "#0066cc" }}>Home</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ padding: "8px 12px", background: "#ff6b6b", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
