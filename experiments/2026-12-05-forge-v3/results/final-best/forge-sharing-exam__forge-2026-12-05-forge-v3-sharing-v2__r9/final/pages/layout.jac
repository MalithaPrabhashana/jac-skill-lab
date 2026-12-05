import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh", "fontFamily": "system-ui"}}>
        {loggedIn and <nav style={{"padding": "1rem", "backgroundColor": "#f0f0f0", "borderBottom": "1px solid #ddd"}}>
            <div style={{"maxWidth": "1200px", "margin": "0 auto", "display": "flex", "gap": "2rem", "alignItems": "center"}}>
                <Link to="/" style={{"textDecoration": "none", "color": "#333"}}>📖 My Recipes</Link>
                <Link to="/shared" style={{"textDecoration": "none", "color": "#333"}}>🤝 Shared with Me</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "auto", "padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
            </div>
        </nav>}
        <div style={{"flex": "1", "padding": "2rem"}}>
            <Outlet/>
        </div>
    </div>
}
