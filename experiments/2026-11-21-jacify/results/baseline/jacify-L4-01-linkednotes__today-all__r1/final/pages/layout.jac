"""Root layout: shows a log-out control once signed in."""

import from "@jac/runtime" { Outlet, useLocation, useNavigate, jacLogout, jacIsLoggedIn }

def:pub Shell -> JsxLayout {
    useLocation();
    loggedIn = jacIsLoggedIn();
    nav = useNavigate();

    def onLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {loggedIn and <nav><button onClick={onLogout}>Log out</button></nav>}
        <Outlet />
    </div>
}
