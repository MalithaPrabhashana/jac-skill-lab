import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1200px", "margin": "0 auto"}}>
        {loggedIn and <nav style={{"background": "#f0f0f0", "padding": "1rem", "marginBottom": "1rem", "borderRadius": "4px"}}>
            <span style={{"fontWeight": "bold"}}>Team Inbox</span>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"float": "right"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
