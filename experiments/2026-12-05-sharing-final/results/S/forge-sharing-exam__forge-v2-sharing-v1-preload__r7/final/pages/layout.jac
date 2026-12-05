import from "@jac/runtime" {
    Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "display": "flex", "gap": "20px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>My Recipes</Link>
            <Link to="/shared-with-me" style={{"textDecoration": "none", "color": "#0066cc"}}>Shared With Me</Link>
            <Link to="/recipe/new" style={{"textDecoration": "none", "color": "#0066cc"}}>New Recipe</Link>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{"marginLeft": "auto", "padding": "5px 15px", "cursor": "pointer"}}>Log Out</button>
        </nav>}
        <Outlet/>
    </div>
}
