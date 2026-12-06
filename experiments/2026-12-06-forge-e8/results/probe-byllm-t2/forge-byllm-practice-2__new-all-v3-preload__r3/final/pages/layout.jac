import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui" }}>
        {loggedIn and <div style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <h1 style={{ margin: "0 0 10px 0" }}>Guest Message Triage</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </div>}
        <Outlet/>
    </div>
}
