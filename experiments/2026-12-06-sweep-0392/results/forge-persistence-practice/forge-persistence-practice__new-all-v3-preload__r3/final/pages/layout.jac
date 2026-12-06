import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"minHeight": "100vh", "background": "#f5f5f5"}}>
        {loggedIn and <nav style={{"background": "#333", "color": "white", "padding": "1rem", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"color": "white", "textDecoration": "none", "fontWeight": "bold", "fontSize": "1.5rem"}}>
                Notes
            </Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{"background": "#d9534f", "color": "white", "border": "none", "padding": "0.5rem 1rem", "cursor": "pointer", "borderRadius": "4px"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
