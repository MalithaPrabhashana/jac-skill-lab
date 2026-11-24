import from "@jac/runtime" { Link, Outlet, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loggedIn: bool = jacIsLoggedIn();

    <div>
        {loggedIn and
            <nav>
                <Link to="/people">People</Link>
                <Link to="/jobs">Jobs</Link>
                <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
            </nav>
        }
        <Outlet/>
    </div>
}
