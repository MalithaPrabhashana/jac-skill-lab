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
            <Link to="/summaries">My summaries</Link>
            {<button onClick={logout}>Log out</button> if signed_in else None}
        </header>
        <main><Outlet /></main>
    </div>
}
