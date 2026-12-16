"""The app shell around every page: sign-in gate, the sidebar of courses, theme switch and the page itself."""

import asyncio;
import from "@jac/runtime" {
    Link,
    Outlet,
    RemoteError,
    navigate,
    signed_in,
    signed_in_name,
    sign_out,
    useLocation,
}

def initial_theme -> str;
def CourseForm(on_close: any, on_created: any) -> JsxElement;
def:pub layout -> JsxLayout;
