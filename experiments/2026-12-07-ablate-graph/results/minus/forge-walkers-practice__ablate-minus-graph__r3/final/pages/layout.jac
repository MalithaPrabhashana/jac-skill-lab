import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px", "borderBottom": "2px solid #ccc", "paddingBottom": "15px"}}>
            <Link to="/" style={{"fontSize": "24px", "fontWeight": "bold", "textDecoration": "none", "color": "#333"}}>✈️ Trip Planner</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
