import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div class="app-layout">
        {loggedIn and <nav class="header">
            <div class="header-content">
                <h1>HostLog</h1>
                <div class="nav-right">
                    <Link to="/">Messages</Link>
                    <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
                </div>
            </div>
        </nav>}
        <main>
            <Outlet/>
        </main>
    </div>
}
