import from "@jac/runtime" { Outlet, Link, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {if jacIsLoggedIn() {
            <nav>
                <Link to="/people">People</Link>
                <Link to="/jobs">Jobs</Link>
                <button onClick={handleLogout}>Log out</button>
            </nav>
        }}
        <Outlet />
    </div>
}
