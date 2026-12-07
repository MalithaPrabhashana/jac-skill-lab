import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1000px", "margin": "0 auto"}}>
        {loggedIn and <nav style={{"padding": "1rem", "borderBottom": "1px solid #ddd", "marginBottom": "1rem"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>Team Inbox</h1>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
