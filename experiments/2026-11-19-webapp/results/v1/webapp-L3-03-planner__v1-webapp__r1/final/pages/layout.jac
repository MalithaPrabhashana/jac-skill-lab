import from "@jac/runtime" { Link, Outlet, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loggedIn: bool = jacIsLoggedIn();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        <nav>
            <Link to="/">Courses</Link>
            <Link to="/due">Due</Link>
            {loggedIn and <button onClick={lambda { doLogout(); }}>Log out</button>}
        </nav>
        <Outlet/>
    </div>
}
