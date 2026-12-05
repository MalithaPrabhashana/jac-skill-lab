import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"marginRight": "20px", "textDecoration": "none", "color": "#0066cc"}}>Recipes</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{"float": "right", "padding": "8px 16px", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
