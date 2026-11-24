import from "@jac/runtime" { Outlet, Link, useNavigate, useLocation, jacIsLoggedIn, jacLogout }
import from components.ui.button { Button }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    location = useLocation();
    signed_in = jacIsLoggedIn() and location.pathname != "/login";

    def logout {
        jacLogout();
        nav("/login");
    }

    <div className="shell">
        <header className="header">
            <Link to="/tasks" className="brand">My tasks</Link>
            {<Button variant="ghost" size="sm" onClick={logout}>Log out</Button> if signed_in else None}
        </header>
        <main className="main"><Outlet /></main>
    </div>
}
