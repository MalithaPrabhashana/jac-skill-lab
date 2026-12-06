import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", padding: "1rem", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "2rem", paddingBottom: "1rem", borderBottom: "1px solid #ccc" }}>
            <h1 style={{ margin: "0 0 1rem 0" }}>📔 Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{ padding: "0.5rem 1rem", cursor: "pointer" }}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
