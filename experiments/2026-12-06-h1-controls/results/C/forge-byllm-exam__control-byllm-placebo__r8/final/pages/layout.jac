import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <header>
            <h1>Bakery Feedback Log</h1>
            {loggedIn and <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>}
        </header>
        <main>
            <Outlet/>
        </main>
    </div>
}
