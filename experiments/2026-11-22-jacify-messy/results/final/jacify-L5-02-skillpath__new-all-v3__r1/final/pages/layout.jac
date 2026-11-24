import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    showHeader: bool = loggedIn and loc.pathname != "/login";

    <div>
        {showHeader and <header>
            <Link to="/topics">Topics</Link>
            <Link to="/ready">Ready</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </header>}
        <main>
            <Outlet/>
        </main>
    </div>
}
