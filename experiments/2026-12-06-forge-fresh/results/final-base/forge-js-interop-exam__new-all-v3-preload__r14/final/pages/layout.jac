import from "@jac/runtime" { Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        newLoggedIn: bool = jacIsLoggedIn();
        if newLoggedIn != loggedIn {
            loggedIn = newLoggedIn;
            if not newLoggedIn and loc.pathname != "/login" {
                nav("/login");
            }
        }
    }

    <div>
        {loggedIn and <nav style={{"padding": "10px", "borderBottom": "1px solid #ccc"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>Journal</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; }}>Log out</button>
            </div>
        </nav>}
        {loggedIn and <div style={{"padding": "20px"}}><Outlet/></div>}
    </div>
}
