import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav>
            <div>
                <Link to="/">📝 Notes</Link>
            </div>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>
                Log out
            </button>
        </nav>}
        <div>
            <Outlet/>
        </div>
    </div>
}
