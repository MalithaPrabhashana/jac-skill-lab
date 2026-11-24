import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    loc = useLocation();
    nav = useNavigate();

    async def doLogout {
        jacLogout();
        loggedIn = False;
        nav("/login");
    }

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "display": "flex", "gap": "10px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>Docs</Link>
            <button onClick={lambda { doLogout(); }} style={{"marginLeft": "auto", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
