import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, -apple-system, sans-serif" }}>
        <header style={{ marginBottom: "20px" }}>
            <h1>📔 My Journal</h1>
            {loggedIn and <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{ padding: "8px 16px", cursor: "pointer" }}>Log out</button>}
        </header>
        <Outlet/>
    </div>
}
