import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "display": "flex", "gap": "15px", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>Feedback Log</Link>
            <button
                onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{"marginLeft": "auto", "padding": "8px 16px", "background": "#ddd", "border": "none", "cursor": "pointer", "borderRadius": "4px"}}
            >
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
