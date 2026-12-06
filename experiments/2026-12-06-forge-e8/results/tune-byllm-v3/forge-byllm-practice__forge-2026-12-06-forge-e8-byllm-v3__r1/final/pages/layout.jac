import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "20px", fontFamily: "system-ui" }}>
        {loggedIn and <nav style={{ marginBottom: "30px", paddingBottom: "20px", borderBottom: "1px solid #ccc" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <Link to="/" style={{ fontSize: "24px", fontWeight: "bold", textDecoration: "none", color: "inherit" }}>
                    📋 Briefly
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ padding: "8px 16px", cursor: "pointer" }}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
