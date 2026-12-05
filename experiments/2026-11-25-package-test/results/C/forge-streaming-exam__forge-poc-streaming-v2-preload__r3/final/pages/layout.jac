import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ padding: "1rem", backgroundColor: "#f0f0f0", borderBottom: "1px solid #ccc" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", maxWidth: "1200px", margin: "0 auto" }}>
                <Link to="/" style={{ fontSize: "1.25rem", fontWeight: "bold", textDecoration: "none", color: "#333" }}>
                    Study Helper
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ padding: "0.5rem 1rem", backgroundColor: "#333", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Log out
                </button>
            </div>
        </nav>}
        <div style={{ flex: 1 }}>
            <Outlet/>
        </div>
    </div>
}
