import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "900px", "margin": "0 auto", "padding": "16px"}}>
        {loggedIn and <nav style={{"marginBottom": "24px", "borderBottom": "1px solid #ddd", "paddingBottom": "16px"}}>
            <Link to="/" style={{"marginRight": "16px", "textDecoration": "none", "color": "#0066cc"}}>Inbox</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{"float": "right", "padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
