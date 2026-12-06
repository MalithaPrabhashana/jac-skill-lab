import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav>
            <div>
                <Link to="/">📄 Documents</Link>
                <Link to="/shared">Shared with me</Link>
            </div>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }}>
                Log out
            </button>
        </nav>}
        <div>
            <Outlet/>
        </div>
    </div>
}
