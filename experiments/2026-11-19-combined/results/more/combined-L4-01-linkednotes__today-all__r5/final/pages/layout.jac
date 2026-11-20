"""Root layout: shows a Log out button for a logged-in user."""

import from "@jac/runtime" { Outlet, useNavigate, jacIsLoggedIn, jacLogout }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def handle_logout {
        jacLogout();
        nav("/login");
    }

    <div>
        {<button onClick={handle_logout}>Log out</button> if jacIsLoggedIn() else None}
        <Outlet />
    </div>
}
