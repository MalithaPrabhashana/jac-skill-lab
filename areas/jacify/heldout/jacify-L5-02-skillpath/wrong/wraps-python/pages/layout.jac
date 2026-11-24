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
        {<header>
            <Link to="/topics">Topics</Link>
            <Link to="/ready">Ready</Link>
            <button onClick={logout}>Log out</button>
        </header> if signed_in else None}
        <main><Outlet /></main>
    </div>
}
