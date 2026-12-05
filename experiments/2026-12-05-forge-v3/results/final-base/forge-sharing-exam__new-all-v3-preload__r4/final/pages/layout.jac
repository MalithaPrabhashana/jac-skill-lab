import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "sans-serif", "padding": "20px", "maxWidth": "800px", "margin": "0 auto"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "borderBottom": "2px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"marginRight": "15px"}}>Recipes</Link>
            <Link to="/add" style={{"marginRight": "15px"}}>Add Recipe</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"float": "right"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
