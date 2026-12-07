import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <Link to="/">📥 Inbox</Link>
            <span style={{ marginLeft: "20px" }}>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ cursor: "pointer" }}>
                    Log out
                </button>
            </span>
        </nav>}
        <Outlet/>
    </div>
}
