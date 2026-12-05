import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav style={{"display": "flex", "gap": "1rem", "padding": "1rem", "borderBottom": "1px solid #ccc"}}>
            <Link to="/">My Recipes</Link>
            <Link to="/shared">Shared with Me</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"marginLeft": "auto"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
