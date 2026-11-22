import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    def logOut {
        jacLogout();
        loggedIn = False;
        nav("/login");
    }

    <div>
        {(loggedIn and loc.pathname != "/login") and <header>
            <Link to="/topics">Topics</Link>
            <Link to="/ready">Ready</Link>
            <button onClick={lambda { logOut(); }}>Log out</button>
        </header>}
        <main>
            <Outlet/>
        </main>
    </div>
}
