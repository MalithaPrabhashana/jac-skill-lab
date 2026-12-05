import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn(),
        username: str = "";

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <div>
                    <Link to="/" style={{"marginRight": "20px", "textDecoration": "none", "color": "#0066cc"}}>Recipes</Link>
                </div>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{"padding": "8px 16px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
