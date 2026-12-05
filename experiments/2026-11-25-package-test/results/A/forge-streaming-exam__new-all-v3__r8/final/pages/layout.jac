import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh", "fontFamily": "system-ui, sans-serif"}}>
        {loggedIn and <nav style={{"backgroundColor": "#f0f0f0", "padding": "1rem", "borderBottom": "1px solid #ddd"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "maxWidth": "1200px", "margin": "0 auto"}}>
                <Link to="/" style={{"fontSize": "1.2rem", "fontWeight": "bold", "textDecoration": "none", "color": "#333"}}>
                    📚 Study Helper
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <div style={{"flex": "1"}}>
            <Outlet/>
        </div>
    </div>
}
