"""The frame around every page: sign-in and sign-up for a visitor, and for a cook the bar of links, theme and sign-out."""

import from "@jac/runtime" {
    Link,
    Outlet,
    RemoteError,
    sign_in_asks,
    sign_in_with,
    sign_out,
    signed_in_as,
    useLocation,
}

def NavLink(to: str, label: str, current: str) -> JsxElement;

def:pub layout -> JsxLayout;
