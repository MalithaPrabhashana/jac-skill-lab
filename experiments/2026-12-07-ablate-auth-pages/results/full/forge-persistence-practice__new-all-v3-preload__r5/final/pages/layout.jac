import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ maxWidth: "800px", margin: "0 auto", padding: "20px", fontFamily: "system-ui" }}>
        {loggedIn and <nav style={{ marginBottom: "30px", paddingBottom: "20px", borderBottom: "1px solid #ccc" }}>
            <Link to="/" style={{ marginRight: "20px", textDecoration: "none", color: "#0066cc" }}>Notes</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{ padding: "8px 16px", cursor: "pointer" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
