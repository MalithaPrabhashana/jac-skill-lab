import from "@jac/runtime" { Outlet, jacLogout, jacIsLoggedIn, useNavigate }

def:pub RootShell() -> JsxLayout {
    nav = useNavigate();

    def handleLogout() -> None {
        jacLogout();
        nav("/login");
    }

    <div>
        {if jacIsLoggedIn() { <button onClick={handleLogout}>Log out</button> }}
        <Outlet />
    </div>
}
