import from "@jac/runtime" { Outlet, Link, jacIsLoggedIn, jacLogout, useNavigate }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handle_logout {
        jacLogout();
        nav("/login");
    }

    <div>
        {if jacIsLoggedIn() {
            <nav>
                <Link to="/people">People</Link>
                <Link to="/jobs">Jobs</Link>
                <button type="button" onClick={handle_logout}>Log out</button>
            </nav>
        }}
        <Outlet />
    </div>
}
