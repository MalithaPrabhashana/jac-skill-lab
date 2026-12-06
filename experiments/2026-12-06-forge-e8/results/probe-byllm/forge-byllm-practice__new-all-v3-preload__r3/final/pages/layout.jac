import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "2px solid #ddd", "paddingBottom": "15px"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"fontSize": "20px", "fontWeight": "bold", "textDecoration": "none", "color": "#333"}}>
                    📝 Briefly
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
