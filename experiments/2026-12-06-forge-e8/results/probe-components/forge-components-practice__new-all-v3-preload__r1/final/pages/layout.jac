import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"padding": "20px", "fontFamily": "sans-serif"}}>
        {loggedIn and <div style={{"marginBottom": "20px", "borderBottom": "2px solid #ccc", "paddingBottom": "10px"}}>
            <h1>Game Night Scoreboard</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={{"padding": "8px 16px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </div>}
        <Outlet/>
    </div>
}
