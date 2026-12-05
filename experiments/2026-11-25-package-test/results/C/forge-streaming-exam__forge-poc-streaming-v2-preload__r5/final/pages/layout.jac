import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and (
            <div style={{"borderBottom": "1px solid #ddd", "marginBottom": "20px", "paddingBottom": "10px"}}>
                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                    <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "18px", "fontWeight": "bold"}}>📚 Study Helper</Link>
                    <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px"}}>Log out</button>
                </div>
            </div>
        )}
        <Outlet/>
    </div>
}
