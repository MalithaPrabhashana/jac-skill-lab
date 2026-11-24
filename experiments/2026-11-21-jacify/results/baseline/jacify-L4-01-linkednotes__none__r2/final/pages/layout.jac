"""Shared shell: a log-out button once signed in, around every page."""

import from "@jac/runtime" { jacIsLoggedIn, jacLogout, useNavigate, Outlet }

def:pub RootLayout -> JsxLayout {
    nav = useNavigate();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div>
        {<nav><button onClick={doLogout}>Log out</button></nav> if jacIsLoggedIn() else None}
        <Outlet/>
    </div>
}
