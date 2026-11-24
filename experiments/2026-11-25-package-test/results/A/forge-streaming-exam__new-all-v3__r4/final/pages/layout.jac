import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"minHeight": "100vh", "display": "flex", "flexDirection": "column"}}>
        {loggedIn and <nav style={{"padding": "1rem", "backgroundColor": "#f0f0f0", "borderBottom": "1px solid #ccc", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <div style={{"fontSize": "1.5rem", "fontWeight": "bold"}}>StudyStream</div>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <div style={{"flex": "1", "padding": "1rem"}}>
            <Outlet/>
        </div>
    </div>
}
