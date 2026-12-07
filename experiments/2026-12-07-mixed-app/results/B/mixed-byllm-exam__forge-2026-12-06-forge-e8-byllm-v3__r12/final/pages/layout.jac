import from "@jac/runtime" { Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav>
            <div>📬 Team Inbox</div>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>
                Sign out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
