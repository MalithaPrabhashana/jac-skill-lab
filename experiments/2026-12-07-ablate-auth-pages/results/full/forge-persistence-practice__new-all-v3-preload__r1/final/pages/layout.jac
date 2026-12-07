import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <div style={{"borderBottom": "1px solid #ccc", "paddingBottom": "10px", "marginBottom": "20px"}}>
            <nav style={{"display": "flex", "gap": "10px", "alignItems": "center"}}>
                <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>📝 Notes</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"marginLeft": "auto", "padding": "5px 10px", "cursor": "pointer"}}>
                    Log out
                </button>
            </nav>
        </div>}
        <Outlet/>
    </div>
}
