import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "height": "100vh"}}>
        {loggedIn and <nav style={{"backgroundColor": "#f0f0f0", "padding": "1rem", "borderBottom": "1px solid #ddd"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>Feedback Analyzer</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <div style={{"flex": "1", "padding": "1rem", "overflow": "auto"}}>
            <Outlet/>
        </div>
    </div>
}
