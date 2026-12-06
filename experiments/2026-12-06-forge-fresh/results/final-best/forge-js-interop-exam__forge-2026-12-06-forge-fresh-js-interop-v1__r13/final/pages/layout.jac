import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui", "maxWidth": "600px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "30px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <div>
                <span style={{"marginRight": "20px"}}>📔 My Journal</span>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{"padding": "5px 10px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
