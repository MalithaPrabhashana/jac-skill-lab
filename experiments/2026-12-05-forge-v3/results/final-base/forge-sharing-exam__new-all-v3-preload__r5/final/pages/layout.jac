import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = False;

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = True; }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "display": "flex", "gap": "20px", "borderBottom": "2px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>Recipes</Link>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{"marginLeft": "auto", "padding": "8px 16px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
