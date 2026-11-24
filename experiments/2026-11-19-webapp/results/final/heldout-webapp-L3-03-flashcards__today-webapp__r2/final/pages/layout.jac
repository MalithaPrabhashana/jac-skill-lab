import from "@jac/runtime" { Outlet, jacLogout, jacIsLoggedIn, useNavigate }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    if jacIsLoggedIn() {
        return <div>
            <button onClick={handleLogout}>Log out</button>
            <Outlet />
        </div>;
    }
    return <div>
        <Outlet />
    </div>;
}
