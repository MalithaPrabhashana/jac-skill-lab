import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loc = useLocation();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {jacIsLoggedIn() and <button onClick={lambda { doLogout(); }}>Log out</button>}
        <Outlet/>
    </div>
}
