import from "@jac/runtime" { Outlet, Link, jacIsLoggedIn, jacLogout, useNavigate }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handle_logout {
        jacLogout();
        nav("/login");
    }

    if jacIsLoggedIn() {
        return (
            <div>
                <nav>
                    <Link to="/people">People</Link>
                    <Link to="/jobs">Jobs</Link>
                    <button onClick={handle_logout}>Log out</button>
                </nav>
                <Outlet />
            </div>
        );
    }
    return <Outlet />;
}
