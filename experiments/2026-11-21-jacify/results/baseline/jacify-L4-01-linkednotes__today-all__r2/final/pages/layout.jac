"""Root shell: a log-out button when signed in, wrapping every page."""

import from "@jac/runtime" { Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    loc = useLocation();
    nav = useNavigate();

    can with loc.pathname entry {
        loggedIn = jacIsLoggedIn();
    }

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {if loggedIn {
            <nav><button onClick={doLogout}>Log out</button></nav>
        }}
        <Outlet />
    </div>
}
