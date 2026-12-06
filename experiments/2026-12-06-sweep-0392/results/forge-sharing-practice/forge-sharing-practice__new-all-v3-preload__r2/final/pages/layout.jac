import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    has username: str = "";

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "sans-serif", "minHeight": "100vh", "backgroundColor": "#fafafa"}}>
        {loggedIn and <nav style={{"backgroundColor": "#333", "color": "white", "padding": "15px 20px", "marginBottom": "20px"}}>
            <div style={{"maxWidth": "1000px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <div style={{"fontSize": "18px", "fontWeight": "bold"}}>
                    <Link to="/" style={{"color": "white", "textDecoration": "none"}}>📄 Documents</Link>
                </div>
                <div style={{"display": "flex", "gap": "15px", "alignItems": "center"}}>
                    <Link to="/shared" style={{"color": "white", "textDecoration": "none"}}>Shared with me</Link>
                    <button
                        onClick={lambda {
                            jacLogout();
                            loggedIn = False;
                            nav("/login");
                        }}
                        style={{"padding": "8px 15px", "cursor": "pointer", "backgroundColor": "#555", "color": "white", "border": "none", "borderRadius": "4px"}}
                    >
                        Log out
                    </button>
                </div>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
