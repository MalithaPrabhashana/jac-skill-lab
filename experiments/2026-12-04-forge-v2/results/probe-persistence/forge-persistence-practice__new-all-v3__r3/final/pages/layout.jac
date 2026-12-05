import from "@jac/runtime" {
    Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        {loggedIn and <nav style={{"padding": "1rem", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "fontWeight": "bold"}}>Keep Notes</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <div style={{"flex": "1", "padding": "1rem"}}>
            <Outlet/>
        </div>
    </div>
}
