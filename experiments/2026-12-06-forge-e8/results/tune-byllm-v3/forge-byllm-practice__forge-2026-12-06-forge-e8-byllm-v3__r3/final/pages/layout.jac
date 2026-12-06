import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div class="container">
        {loggedIn and <nav class="header">
            <h1>Briefly</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
