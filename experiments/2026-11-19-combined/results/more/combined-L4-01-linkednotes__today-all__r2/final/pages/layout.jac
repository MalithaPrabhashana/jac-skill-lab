import from "@jac/runtime" { Outlet, jacLogout, jacIsLoggedIn, useNavigate }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    <div className="app-shell">
        {if jacIsLoggedIn() {
            <button onClick={handleLogout}>Log out</button>
        }}
        <Outlet />
    </div>
}
