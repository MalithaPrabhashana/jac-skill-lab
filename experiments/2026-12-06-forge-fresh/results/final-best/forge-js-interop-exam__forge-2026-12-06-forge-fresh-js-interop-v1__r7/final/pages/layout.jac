import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    nav_style: dict[str, object] = {"padding": "15px", "background": "#f5f5f5", "display": "flex", "justifyContent": "space-between", "alignItems": "center"};
    h2_style: dict[str, object] = {"margin": "0"};
    btn_style: dict[str, object] = {"padding": "8px 16px", "cursor": "pointer"};

    <div>
        {loggedIn and <nav style={nav_style}>
            <h2 style={h2_style}>My Journal</h2>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={btn_style}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
