import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "30px", paddingBottom: "20px", borderBottom: "2px solid #ccc" }}>
            <h1 style={{ margin: "0 0 10px 0" }}>🏆 Game Night Scoreboard</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{ padding: "8px 16px", cursor: "pointer", background: "#ff6b6b", color: "white", border: "none", borderRadius: "4px" }}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
