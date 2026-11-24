import from "@jac/runtime" { Outlet, jacIsLoggedIn, jacLogout, useNavigate }

def:pub RootLayout() -> JsxLayout {
    nav = useNavigate();

    def handle_logout() {
        jacLogout();
        nav("/login");
    }

    <div>
        {if jacIsLoggedIn() { <button onClick={handle_logout}>Log out</button> }}
        <Outlet />
    </div>
}
