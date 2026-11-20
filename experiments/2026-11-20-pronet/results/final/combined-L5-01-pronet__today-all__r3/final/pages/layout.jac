import from "@jac/runtime" { Outlet, Link, jacIsLoggedIn, jacLogout, useNavigate }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    if not jacIsLoggedIn() {
        return <Outlet />;
    }

    <div>
        <nav>
            <Link to="/people">People</Link>
            <Link to="/jobs">Jobs</Link>
            <button type="button" onClick={handleLogout}>Log out</button>
        </nav>
        <Outlet />
    </div>
}
