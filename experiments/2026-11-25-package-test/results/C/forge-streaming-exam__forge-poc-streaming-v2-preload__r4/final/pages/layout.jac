import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav class="header">
            <div class="container">
                <Link to="/" class="logo">StudyStream</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} class="logout-btn">
                    Log out
                </button>
            </div>
        </nav>}
        <div class="main">
            <Outlet/>
        </div>
    </div>
}
