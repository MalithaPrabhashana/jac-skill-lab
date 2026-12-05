import from "@jac/runtime" { Outlet, Link, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    location = useLocation();
    signed_in = jacIsLoggedIn() and location.pathname != "/login";

    def logout {
        jacLogout();
        nav("/login");
    }

    <div>
        <header>
            <Link to="/docs">My documents</Link>
            {<Link to="/shared">Shared with me</Link> if signed_in else None}
            {<button onClick={logout}>Log out</button> if signed_in else None}
        </header>
        <main><Outlet /></main>
    </div>
}
