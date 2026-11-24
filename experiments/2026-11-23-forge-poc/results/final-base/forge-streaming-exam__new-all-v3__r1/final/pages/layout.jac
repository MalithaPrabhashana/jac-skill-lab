import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{ display: "flex", flexDirection: "column", height: "100vh", fontFamily: "system-ui, -apple-system, sans-serif" }}>
        {loggedIn and <div style={{ padding: "1rem 2rem", borderBottom: "1px solid #e0e0e0", backgroundColor: "#fafafa", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
            <h1 style={{ margin: 0, fontSize: "1.5rem" }}>📚 Study Helper</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ padding: "0.5rem 1rem", backgroundColor: "#1976d2", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Log out</button>
        </div>}
        <div style={{ flex: 1, overflow: "auto" }}>
            <Outlet/>
        </div>
    </div>
}
