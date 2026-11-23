import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav style={{"padding": "10px", "background": "#f0f0f0", "marginBottom": "20px"}}>
            <Link to="/">Home</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "10px"}}>Log out</button>
        </nav>}
        <div style={{"padding": "20px"}}>
            <Outlet/>
        </div>
    </div>
}
