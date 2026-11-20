import from "@jac/runtime" { Outlet, Link, useNavigate, useLocation, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loc = useLocation();
    showNav: bool = loc.pathname != "/login";

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {showNav and
            <nav>
                <Link to="/people">People</Link>
                <Link to="/jobs">Jobs</Link>
                <button onClick={lambda { doLogout(); }}>Log out</button>
            </nav>
        }
        <Outlet/>
    </div>
}
