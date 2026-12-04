import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "display": "flex", "gap": "15px", "borderBottom": "1px solid #ccc", "paddingBottom": "15px"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>Documents</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "auto", "padding": "8px 16px", "backgroundColor": "#ddd", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
