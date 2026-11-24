import from "@jac/runtime" { Outlet, useNavigate, jacIsLoggedIn, jacLogout }

def:pub RootLayout() -> JsxLayout {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {if jacIsLoggedIn() {
            <button type="button" onClick={handleLogout}>Log out</button>
        }}
        <Outlet />
    </div>
}
