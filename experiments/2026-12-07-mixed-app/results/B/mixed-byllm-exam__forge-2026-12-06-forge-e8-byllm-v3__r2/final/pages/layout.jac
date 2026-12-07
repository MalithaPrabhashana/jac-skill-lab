import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div>
        {loggedIn and <nav>
            <Link to="/">Inbox</Link>
            {" | "}
            <Link to="/shared">Shared with me</Link>
            {" | "}
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
            }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
