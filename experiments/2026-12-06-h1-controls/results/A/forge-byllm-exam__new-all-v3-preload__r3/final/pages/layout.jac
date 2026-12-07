import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <div style={{ display: "flex", justifyContent: "space-between", marginBottom: "20px", borderBottom: "1px solid #ccc", paddingBottom: "10px" }}>
            <h1>Feedback Log</h1>
            {loggedIn and <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }}>Log out</button>}
        </div>
        <Outlet/>
    </div>
}
