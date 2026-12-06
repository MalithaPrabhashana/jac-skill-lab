import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "paddingBottom": "20px", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"fontSize": "18px", "fontWeight": "bold", "textDecoration": "none", "color": "#0066cc"}}>Briefly</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
