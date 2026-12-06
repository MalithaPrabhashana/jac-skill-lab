import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    navStyle: dict[str, object] = {"borderBottom": "1px solid #ccc", "padding": "1rem", "marginBottom": "1rem"};
    h1Style: dict[str, object] = {"margin": "0 0 1rem 0"};

    <div>
        {loggedIn and <nav style={navStyle}>
            <h1 style={h1Style}>Bakery Feedback</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
