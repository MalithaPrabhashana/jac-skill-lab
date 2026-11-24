import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        {loggedIn and <nav style={{ padding: "1rem", backgroundColor: "#333", color: "white", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
            <Link to="/" style={{ color: "white", textDecoration: "none", fontSize: "1.2rem" }}>📝 Reminders</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ padding: "0.5rem 1rem", backgroundColor: "#666", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Log out</button>
        </nav>}
        <main style={{ padding: "2rem" }}>
            <Outlet/>
        </main>
    </div>
}
