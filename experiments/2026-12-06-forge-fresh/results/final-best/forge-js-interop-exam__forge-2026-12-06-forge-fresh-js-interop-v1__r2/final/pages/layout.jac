import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "600px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px", "borderBottom": "2px solid #ddd", "paddingBottom": "15px"}}>
            <h1 style={{"margin": "0"}}>My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Log out</button>
        </div>}
        <Outlet/>
    </div>
}
