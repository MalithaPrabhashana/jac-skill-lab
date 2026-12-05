import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        local = jacIsLoggedIn();
        loggedIn = local;
    }

    <div>
        {loggedIn and <nav>
            <div>
                <Link to="/">Recipe Box</Link>
                <Link to="/">Home</Link>
                <Link to="/add">+ New Recipe</Link>
            </div>
            <button onClick={lambda {
                local_logout = True;
                jacLogout();
                loggedIn = False;
                nav("/login");
            }}>Log out</button>
        </nav>}
        <div>
            <Outlet/>
        </div>
    </div>
}
