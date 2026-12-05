import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        {loggedIn and <nav style={{"backgroundColor": "#f0f0f0", "padding": "1rem", "borderBottom": "1px solid #ccc"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"textDecoration": "none", "color": "black", "fontSize": "1.2rem", "fontWeight": "bold"}}>
                    📄 SharedDocs
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <div style={{"flex": "1", "padding": "2rem"}}>
            <Outlet/>
        </div>
    </div>
}
