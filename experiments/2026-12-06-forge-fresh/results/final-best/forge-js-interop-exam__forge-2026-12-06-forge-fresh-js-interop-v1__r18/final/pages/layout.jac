import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <Link to="/">My Journal</Link>
            <span> | </span>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ background: "none", border: "none", color: "#0066cc", cursor: "pointer", textDecoration: "underline" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
