import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "600px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <div style={{"marginBottom": "20px", "padding": "10px", "backgroundColor": "#f0f0f0", "borderRadius": "4px"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"textDecoration": "none", "color": "inherit"}}>
                    <h1 style={{"margin": "0", "fontSize": "24px"}}>📔 My Journal</h1>
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "8px 16px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </div>}
        <Outlet/>
    </div>
}
