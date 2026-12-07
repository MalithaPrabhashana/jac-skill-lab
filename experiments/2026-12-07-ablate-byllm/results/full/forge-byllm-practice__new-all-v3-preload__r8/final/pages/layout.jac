import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "20px", fontFamily: "system-ui" }}>
        {loggedIn and <nav style={{ marginBottom: "30px", paddingBottom: "15px", borderBottom: "1px solid #ccc" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <Link to="/" style={{ fontSize: "18px", fontWeight: "bold", textDecoration: "none", color: "#000" }}>
                    Briefly
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ padding: "8px 16px", backgroundColor: "#f0f0f0", border: "1px solid #ccc", borderRadius: "4px", cursor: "pointer" }}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
