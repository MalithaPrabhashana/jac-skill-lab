"""The frame around every page: the top bar, the theme switch, and the guard that sends signed-out visitors to log in."""

import from "@jac/runtime" {
    Link,
    Outlet,
    __getLocalStorage,
    __setLocalStorage,
    navigate,
    sign_out,
    signed_in_as,
    useLocation,
}

def:pub layout -> JsxLayout;
