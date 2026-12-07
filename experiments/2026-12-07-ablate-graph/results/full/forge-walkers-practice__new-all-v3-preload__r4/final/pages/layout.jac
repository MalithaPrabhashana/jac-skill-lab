import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "sans-serif", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"marginRight": "15px"}}>Trip Planner</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
