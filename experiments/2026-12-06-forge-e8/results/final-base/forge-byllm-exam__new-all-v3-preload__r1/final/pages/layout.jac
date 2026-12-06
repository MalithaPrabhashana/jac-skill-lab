import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        <nav style={{ backgroundColor: "#333", padding: "1rem", color: "white" }}>
            <div style={{ maxWidth: "1200px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <h1 style={{ margin: "0" }}>Feedback Log</h1>
                {loggedIn and <button
                    onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{ padding: "0.5rem 1rem", backgroundColor: "#555", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >Log out</button>}
            </div>
        </nav>
        <div style={{ maxWidth: "1200px", margin: "0 auto", padding: "2rem 1rem" }}>
            <Outlet/>
        </div>
    </div>
}
