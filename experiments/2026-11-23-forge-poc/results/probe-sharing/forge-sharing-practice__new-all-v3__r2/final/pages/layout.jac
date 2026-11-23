import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"minHeight": "100vh", "backgroundColor": "#f5f5f5"}}>
        {loggedIn and <nav style={{"backgroundColor": "#333", "padding": "1rem", "color": "white", "marginBottom": "1rem"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "maxWidth": "1200px", "margin": "0 auto"}}>
                <Link to="/" style={{"color": "white", "textDecoration": "none", "fontSize": "1.2rem", "fontWeight": "bold"}}>📄 SharedDocs</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"backgroundColor": "#555", "color": "white", "border": "none", "padding": "0.5rem 1rem", "cursor": "pointer", "borderRadius": "4px"}}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
