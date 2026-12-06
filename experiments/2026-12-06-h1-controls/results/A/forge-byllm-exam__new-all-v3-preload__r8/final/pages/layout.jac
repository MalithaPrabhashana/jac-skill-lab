import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "minHeight": "100vh", "background": "#f5f5f5"}}>
        {loggedIn and <nav style={{"background": "#2c3e50", "color": "white", "padding": "1rem", "marginBottom": "2rem"}}>
            <div style={{"maxWidth": "1200px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"color": "white", "fontWeight": "bold", "textDecoration": "none"}}>📋 Feedback Log</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{"background": "#e74c3c", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
