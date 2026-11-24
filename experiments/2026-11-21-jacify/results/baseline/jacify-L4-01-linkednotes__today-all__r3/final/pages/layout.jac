import from "@jac/runtime" { Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    useLocation();
    nav = useNavigate();
    logged_in = jacIsLoggedIn();

    def do_logout {
        jacLogout();
        nav("/login");
    }

    <div>
        {(<nav><button onClick={do_logout}>Log out</button></nav>) if logged_in else None}
        <Outlet />
    </div>
}
