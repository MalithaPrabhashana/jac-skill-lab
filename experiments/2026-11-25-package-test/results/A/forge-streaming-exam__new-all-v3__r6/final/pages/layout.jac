import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ display: "flex", flexDirection: "column", minHeight: "100vh", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ background: "#2c3e50", color: "white", padding: "1rem", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
            <Link to="/" style={{ color: "white", textDecoration: "none", fontSize: "1.2rem", fontWeight: "bold" }}>StudyStream</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ padding: "0.5rem 1rem", background: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Log out</button>
        </nav>}
        <main style={{ flex: "1", display: "flex", flexDirection: "column" }}>
            <Outlet/>
        </main>
    </div>
}
