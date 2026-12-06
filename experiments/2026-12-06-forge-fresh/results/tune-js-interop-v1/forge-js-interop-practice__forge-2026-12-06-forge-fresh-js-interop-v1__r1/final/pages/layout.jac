import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"padding": "20px", "fontFamily": "sans-serif"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "paddingBottom": "10px", "borderBottom": "1px solid #ccc"}}>
            <h1 style={{"margin": "0 0 10px 0"}}>Workout Log</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{"padding": "8px 16px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
