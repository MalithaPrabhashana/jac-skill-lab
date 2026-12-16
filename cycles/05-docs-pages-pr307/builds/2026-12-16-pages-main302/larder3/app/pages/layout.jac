"""The frame around every page: the top bar, the theme switch, logging out, and sending visitors to sign in."""

import from "@jac/runtime" {
    Link,
    Outlet,
    navigate,
    sign_out,
    signed_in_as,
    useLocation,
    __getLocalStorage,
    __setLocalStorage,
}

def NavLink(to: str, label: str, path: str) -> JsxElement;

def:pub layout -> JsxLayout;
