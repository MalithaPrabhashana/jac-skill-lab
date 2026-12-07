import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "20px", borderBottom: "1px solid #ccc" }}>
            <span style={{ marginRight: "20px" }}>Feedback Log</span>
            <Link to="/" style={{ marginRight: "20px" }}>Home</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{ cursor: "pointer" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
