import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "paddingBottom": "10px", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1 style={{"margin": "0"}}>📝 Keep Notes</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
