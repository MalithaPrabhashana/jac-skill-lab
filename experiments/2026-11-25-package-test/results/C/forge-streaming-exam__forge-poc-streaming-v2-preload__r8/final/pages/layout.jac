import from "@jac/runtime" { Outlet, Link, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"padding": "20px", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "paddingBottom": "10px", "borderBottom": "1px solid #ddd"}}>
            <Link to="/" style={{"marginRight": "15px", "textDecoration": "none", "color": "#0066cc"}}>Home</Link>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{"padding": "5px 10px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
