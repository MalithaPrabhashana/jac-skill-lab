import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    loc = useLocation();
    nav = useNavigate();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"minHeight": "100vh", "fontFamily": "sans-serif"}}>
        {loggedIn and <nav style={{"backgroundColor": "#f0f0f0", "padding": "1rem", "borderBottom": "1px solid #ccc", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#333", "fontSize": "1.2rem", "fontWeight": "bold"}}>📝 Notes</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <div style={{"padding": "1rem"}}>
            <Outlet/>
        </div>
    </div>
}
