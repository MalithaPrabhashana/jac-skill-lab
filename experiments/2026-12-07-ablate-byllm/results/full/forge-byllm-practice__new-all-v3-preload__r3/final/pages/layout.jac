import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column" }}>
        {loggedIn and <nav style={{ padding: "1rem", backgroundColor: "#f0f0f0", borderBottom: "1px solid #ddd" }}>
            <div style={{ maxWidth: "1200px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <Link to="/" style={{ textDecoration: "none", fontSize: "1.2rem", fontWeight: "bold" }}>Briefly</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ padding: "0.5rem 1rem", cursor: "pointer" }}>Log out</button>
            </div>
        </nav>}
        <div style={{ flex: 1, padding: "1rem" }}>
            <Outlet/>
        </div>
    </div>
}
