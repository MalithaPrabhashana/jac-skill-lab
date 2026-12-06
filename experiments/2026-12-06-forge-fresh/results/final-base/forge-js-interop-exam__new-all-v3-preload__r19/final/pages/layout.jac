import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    container_style: dict[str, str] = {"fontFamily": "system-ui", "maxWidth": "600px", "margin": "0 auto", "padding": "20px"};
    nav_style: dict[str, str] = {"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px", "paddingBottom": "20px", "borderBottom": "1px solid #ddd"};
    title_style: dict[str, str] = {"margin": "0"};
    button_style: dict[str, str] = {"padding": "8px 16px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"};

    <div style={container_style}>
        {loggedIn and <nav style={nav_style}>
            <h1 style={title_style}>📔 My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={button_style}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
