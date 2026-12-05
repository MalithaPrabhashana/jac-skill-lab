import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        {loggedIn and <nav style={{ backgroundColor: "#2c3e50", color: "white", padding: "1rem", display: "flex", gap: "1rem" }}>
            <Link to="/" style={{ color: "white", textDecoration: "none", fontWeight: "bold" }}>My Recipes</Link>
            <Link to="/shared-with-me" style={{ color: "white", textDecoration: "none", fontWeight: "bold" }}>Shared with Me</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ marginLeft: "auto", backgroundColor: "#e74c3c", color: "white", border: "none", padding: "0.5rem 1rem", cursor: "pointer" }}>Log out</button>
        </nav>}
        <div style={{ padding: "2rem", maxWidth: "1200px", margin: "0 auto" }}>
            <Outlet/>
        </div>
    </div>
}
