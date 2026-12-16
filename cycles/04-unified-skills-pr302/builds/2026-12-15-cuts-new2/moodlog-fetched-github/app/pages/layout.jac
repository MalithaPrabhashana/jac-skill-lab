"""The frame around every page: the bar with sign-in and sign-out, and a welcome for whoever is not signed in."""

import from "@jac/runtime" { Link, Outlet, RemoteError, navigate, sign_in, sign_out, signed_in_as }

def Welcome(onEnter: Callable[[], Coroutine[any, any, None]], problem: str) -> JsxElement;

def:pub layout -> JsxLayout;
