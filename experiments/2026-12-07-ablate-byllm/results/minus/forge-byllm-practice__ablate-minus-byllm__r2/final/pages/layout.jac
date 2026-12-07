import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ddd", "paddingBottom": "15px"}}>
            <h1 style={{"margin": "0 0 15px 0"}}>Briefly</h1>
            <div style={{"display": "flex", "gap": "20px", "alignItems": "center"}}>
                <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>Summarize</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{"padding": "8px 16px", "background": "#ddd", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
