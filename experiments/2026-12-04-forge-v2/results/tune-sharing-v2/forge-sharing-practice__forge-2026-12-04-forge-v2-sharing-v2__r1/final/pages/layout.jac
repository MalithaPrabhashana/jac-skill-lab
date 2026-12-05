import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui, -apple-system, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ddd", "paddingBottom": "15px", "display": "flex", "gap": "20px", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "fontWeight": "bold"}}>📄 My Documents</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "auto", "padding": "8px 16px", "background": "#fee", "border": "1px solid #c00", "borderRadius": "4px", "cursor": "pointer", "color": "#c00"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
