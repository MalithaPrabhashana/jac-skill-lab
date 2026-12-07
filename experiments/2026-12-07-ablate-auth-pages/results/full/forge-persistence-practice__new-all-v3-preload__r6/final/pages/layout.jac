import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, -apple-system, sans-serif", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ddd", "paddingBottom": "15px"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"fontSize": "18px", "fontWeight": "bold", "textDecoration": "none", "color": "#0066cc"}}>📝 KeepNotes</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "8px 16px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
