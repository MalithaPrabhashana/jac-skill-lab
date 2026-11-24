import from "@jac/runtime" { Outlet, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loggedIn: bool = jacIsLoggedIn();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {loggedIn and <button onClick={lambda { doLogout(); }}>Log out</button>}
        <Outlet/>
    </div>
}
