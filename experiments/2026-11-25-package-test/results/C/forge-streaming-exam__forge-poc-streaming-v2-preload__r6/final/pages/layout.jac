import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"paddingTop": "0", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        {loggedIn and <nav style={{"backgroundColor": "#f8f9fa", "borderBottom": "1px solid #dee2e6", "padding": "1rem 2rem", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"fontSize": "1.2rem", "fontWeight": "bold", "textDecoration": "none", "color": "#007bff"}}>Study Helper</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <div style={{"padding": "2rem"}}>
            <Outlet/>
        </div>
    </div>
}
