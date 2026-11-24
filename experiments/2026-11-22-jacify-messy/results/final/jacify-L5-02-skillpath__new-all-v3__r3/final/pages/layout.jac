import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has signedIn: bool = False;

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { signedIn = jacIsLoggedIn() and loc.pathname != "/login"; }

    def logOut {
        jacLogout();
        signedIn = False;
        nav("/login");
    }

    <div>
        {signedIn and <header>
            <Link to="/topics">Topics</Link>
            <Link to="/ready">Ready</Link>
            <button onClick={lambda { logOut(); }}>Log out</button>
        </header>}
        <main>
            <Outlet/>
        </main>
    </div>
}
