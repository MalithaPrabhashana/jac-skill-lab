import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <h1 style={{ margin: "0" }}>Reminders</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{ padding: "8px 16px", cursor: "pointer" }}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
