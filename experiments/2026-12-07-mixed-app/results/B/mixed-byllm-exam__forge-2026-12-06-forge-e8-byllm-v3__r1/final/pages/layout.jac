import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        {loggedIn and <nav style={{"padding": "1rem", "borderBottom": "1px solid #ccc", "backgroundColor": "#f5f5f5"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"textDecoration": "none", "fontSize": "1.2rem", "fontWeight": "bold"}}>Inbox</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <div style={{"flex": "1", "padding": "1rem"}}>
            <Outlet/>
        </div>
    </div>
}
