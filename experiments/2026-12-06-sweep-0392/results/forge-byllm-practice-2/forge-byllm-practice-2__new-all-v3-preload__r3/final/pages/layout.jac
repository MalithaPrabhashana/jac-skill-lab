import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={dict(padding="20px", fontFamily="system-ui")}>
        <div style={dict(marginBottom="20px", borderBottom="1px solid #ccc", paddingBottom="10px")}>
            <h1>Message Triage</h1>
            {loggedIn and <div style={dict(display="flex", justifyContent="space-between", alignItems="center")}>
                <Link to="/" style={dict(marginRight="20px")}>Triage</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={dict(padding="8px 16px", cursor="pointer")}>Log out</button>
            </div>}
        </div>
        <Outlet/>
    </div>
}
