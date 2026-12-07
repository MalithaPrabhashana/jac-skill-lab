import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    async def doLogout {
        jacLogout();
        loggedIn = False;
        nav("/login");
    }

    <div>
        {loggedIn and <div>
            <h1>Feedback Log</h1>
            <button onClick={lambda { doLogout(); }}>
                Log Out
            </button>
        </div>}
        <Outlet/>
    </div>
}
