import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={dict(minHeight="100vh", display="flex", flexDirection="column")}>
        {loggedIn and <nav style={dict(padding="1rem", backgroundColor="#f0f0f0", borderBottom="1px solid #ccc")}>
            <div style={dict(display="flex", justifyContent="space-between", alignItems="center", maxWidth="1200px", margin="0 auto")}>
                <Link to="/" style={dict(fontSize="1.2rem", fontWeight="bold", textDecoration="none", color="#333")}>🗺️ Trip Planner</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={dict(padding="0.5rem 1rem", backgroundColor="#ff6b6b", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                    Log out
                </button>
            </div>
        </nav>}
        <div style={dict(flex="1", display="flex", flexDirection="column")}>
            <Outlet/>
        </div>
    </div>
}
