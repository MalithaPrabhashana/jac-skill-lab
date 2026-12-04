import from "@jac/runtime" { Outlet, Link, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has signed_in: bool = False;

    nav = useNavigate();
    location = useLocation();

    can with [location.pathname] entry {
        signed_in = jacIsLoggedIn() and location.pathname != "/login";
    }

    def logout {
        jacLogout();
        signed_in = False;
        nav("/login");
    }

    <div>
        <header>
            <Link to="/recipes">My recipes</Link>
            {<Link to="/shared">Shared with me</Link> if signed_in else None}
            {<button onClick={logout}>Log out</button> if signed_in else None}
        </header>
        <main><Outlet /></main>
    </div>
}
