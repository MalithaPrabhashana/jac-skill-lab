import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <header>
            <Link to="/people">Contact web</Link>
            {loggedIn and <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }}>Log out</button>}
        </header>
        <main>
            <Outlet/>
        </main>
    </div>
}
