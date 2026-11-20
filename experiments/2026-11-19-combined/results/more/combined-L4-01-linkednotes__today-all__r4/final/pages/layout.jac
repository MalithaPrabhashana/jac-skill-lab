import from "@jac/runtime" { Outlet, jacIsLoggedIn, jacLogout, useNavigate }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {if jacIsLoggedIn() {
            <button type="button" onClick={doLogout}>Log out</button>
        }}
        <Outlet />
    </div>
}
