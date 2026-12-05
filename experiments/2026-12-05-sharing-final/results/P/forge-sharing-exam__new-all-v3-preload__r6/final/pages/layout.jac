import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        {loggedIn and <nav style={{"padding": "1rem", "backgroundColor": "#f0f0f0", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#333", "fontWeight": "bold", "fontSize": "1.2rem"}}>📖 Recipe Box</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px"}}>Log out</button>
        </nav>}
        <div style={{"flex": "1", "padding": "2rem", "maxWidth": "1000px", "margin": "0 auto", "width": "100%"}}>
            <Outlet/>
        </div>
    </div>
}
