import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ddd", "paddingBottom": "15px"}}>
            <h1 style={{"margin": "0 0 15px 0"}}>Bakery Feedback Log</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{"padding": "8px 16px", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
