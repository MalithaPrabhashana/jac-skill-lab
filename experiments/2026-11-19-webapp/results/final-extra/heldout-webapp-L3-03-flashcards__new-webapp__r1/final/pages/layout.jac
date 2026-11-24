import from "@jac/runtime" { Outlet, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loggedIn = jacIsLoggedIn();

    def logOut {
        jacLogout();
        nav("/login");
    }

    <div>
        {loggedIn and <button onClick={lambda { logOut(); }}>Log out</button>}
        <Outlet/>
    </div>
}
