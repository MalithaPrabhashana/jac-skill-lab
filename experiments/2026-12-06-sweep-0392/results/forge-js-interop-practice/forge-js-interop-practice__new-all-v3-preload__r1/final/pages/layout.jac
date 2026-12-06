import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={dict(minHeight="100vh", backgroundColor="#f5f5f5")}>
        {loggedIn and <nav style={dict(padding="16px", backgroundColor="#333", color="white", display="flex", justifyContent="space-between", alignItems="center")}>
            <h1 style={dict(margin="0", fontSize="24px")}>Workout Log</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={dict(padding="8px 16px", backgroundColor="#ff6b6b", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
