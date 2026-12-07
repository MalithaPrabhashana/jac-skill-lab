import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={dict(padding="20px", fontFamily="system-ui")}>
        {loggedIn and <div style={dict(marginBottom="20px", paddingBottom="10px", borderBottom="1px solid #ccc")}>
            <div style={dict(display="flex", justifyContent="space-between", alignItems="center")}>
                <h1 style={dict(margin="0")}>Team Inbox</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={dict(padding="8px 16px", cursor="pointer")}>Log out</button>
            </div>
        </div>}
        <Outlet/>
    </div>
}
