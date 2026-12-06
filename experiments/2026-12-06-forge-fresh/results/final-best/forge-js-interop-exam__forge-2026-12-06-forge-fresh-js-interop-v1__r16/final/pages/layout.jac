import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "600px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <div style={{"marginBottom": "20px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <h1>My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px"}}>Log out</button>
        </div>}
        <Outlet/>
    </div>
}
