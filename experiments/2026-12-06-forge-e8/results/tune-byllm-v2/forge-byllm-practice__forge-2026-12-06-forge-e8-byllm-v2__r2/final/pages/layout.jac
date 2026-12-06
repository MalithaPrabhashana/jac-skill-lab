import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column" }}>
        <nav style={{ background: "#f5f5f5", padding: "1rem", borderBottom: "1px solid #ddd" }}>
            <div style={{ maxWidth: "1200px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <h1 style={{ margin: 0, fontSize: "1.5rem" }}>
                    <Link to="/" style={{ textDecoration: "none", color: "#333" }}>Briefly</Link>
                </h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ background: "#ff6b6b", color: "white", border: "none", padding: "0.5rem 1rem", borderRadius: "4px", cursor: "pointer" }}>
                    Log out
                </button>}
            </div>
        </nav>
        <div style={{ flex: 1, maxWidth: "1200px", width: "100%", margin: "0 auto", padding: "2rem 1rem" }}>
            <Outlet/>
        </div>
    </div>
}
