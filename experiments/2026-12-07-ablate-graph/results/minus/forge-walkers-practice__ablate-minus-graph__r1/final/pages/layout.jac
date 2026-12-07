import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "sans-serif", "padding": "20px"}}>
        <header style={{"borderBottom": "1px solid #ccc", "paddingBottom": "10px", "marginBottom": "20px"}}>
            <h1>Trip Planner</h1>
            {loggedIn and <div style={{"float": "right"}}>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>}
        </header>
        <Outlet/>
    </div>
}
