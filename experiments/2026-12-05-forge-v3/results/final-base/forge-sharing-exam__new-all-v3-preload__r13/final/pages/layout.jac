import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"minHeight": "100vh", "backgroundColor": "#f5f5f5"}}>
        {loggedIn and <nav style={{"backgroundColor": "#333", "color": "white", "padding": "1rem"}}>
            <div style={{"maxWidth": "1200px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"color": "white", "textDecoration": "none", "fontSize": "1.5rem", "fontWeight": "bold"}}>Recipe Box</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"backgroundColor": "#ff6b6b", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
