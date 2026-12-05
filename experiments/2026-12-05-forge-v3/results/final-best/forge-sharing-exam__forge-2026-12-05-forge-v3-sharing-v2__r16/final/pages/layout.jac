import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <Link to="/" style={{ marginRight: "15px", textDecoration: "none", color: "#0066cc" }}>My Recipes</Link>
            <Link to="/shared-with-me" style={{ marginRight: "15px", textDecoration: "none", color: "#0066cc" }}>Shared with Me</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ marginLeft: "auto" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
