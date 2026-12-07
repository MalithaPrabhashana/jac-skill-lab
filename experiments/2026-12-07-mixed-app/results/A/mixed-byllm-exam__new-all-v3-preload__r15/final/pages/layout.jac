import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "2px solid #ccc", "paddingBottom": "15px"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <div>
                    <Link to="/" style={{"marginRight": "20px", "textDecoration": "none", "fontSize": "18px", "fontWeight": "bold"}}>📧 Team Inbox</Link>
                </div>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
