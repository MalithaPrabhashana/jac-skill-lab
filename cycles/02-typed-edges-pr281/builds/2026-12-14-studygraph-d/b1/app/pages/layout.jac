"""The frame around every page: sign-in gate, the sidebar of courses, theme switch and the mobile menu."""

import asyncio;
import from "@jac/runtime" {
    Link,
    Outlet,
    RemoteError,
    navigate,
    sign_out,
    signed_in_as,
    useLocation,
}

def:pub layout -> JsxLayout;
