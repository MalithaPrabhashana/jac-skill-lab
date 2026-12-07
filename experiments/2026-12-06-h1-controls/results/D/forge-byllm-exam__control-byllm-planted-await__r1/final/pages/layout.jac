import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav>
            <div>
                <h1>Bakery Feedback Analyzer</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
