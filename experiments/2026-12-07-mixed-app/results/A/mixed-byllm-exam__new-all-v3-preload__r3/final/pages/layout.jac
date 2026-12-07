import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "paddingBottom": "20px", "borderBottom": "1px solid #ccc"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <div>
                    <Link to="/" style={{"marginRight": "20px", "textDecoration": "none", "color": "#0066cc"}}>Inbox</Link>
                </div>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "8px 16px", "backgroundColor": "#f0f0f0", "border": "1px solid #999", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
