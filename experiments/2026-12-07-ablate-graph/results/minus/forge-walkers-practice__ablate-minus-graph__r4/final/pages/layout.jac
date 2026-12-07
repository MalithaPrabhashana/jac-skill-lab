import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "sans-serif", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <h1 style={{"margin": "0 0 10px 0"}}>Trip Planner</h1>
            <Link to="/">Home</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "10px"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
