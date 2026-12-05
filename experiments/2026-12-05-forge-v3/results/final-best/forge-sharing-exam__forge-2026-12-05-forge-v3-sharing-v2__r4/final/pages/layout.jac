import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "sans-serif"}}>
        {loggedIn and <nav style={{"backgroundColor": "#333", "color": "white", "padding": "10px", "display": "flex", "gap": "15px", "alignItems": "center"}}>
            <Link to="/" style={{"color": "white", "textDecoration": "none"}}>📋 Recipes</Link>
            <Link to="/new" style={{"color": "white", "textDecoration": "none"}}>➕ New Recipe</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "auto"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
