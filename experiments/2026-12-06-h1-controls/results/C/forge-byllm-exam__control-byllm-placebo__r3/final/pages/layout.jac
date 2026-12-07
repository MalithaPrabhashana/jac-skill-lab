import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav style={{"padding": "1rem", "borderBottom": "1px solid #ccc", "marginBottom": "1rem"}}>
            <Link to="/">Feedback Log</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "1rem"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
