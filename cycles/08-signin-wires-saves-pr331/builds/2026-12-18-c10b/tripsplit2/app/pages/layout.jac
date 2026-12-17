"""The frame around every page: the app's name, who is signed in, and a way to sign out."""

import from "@jac/runtime" { Link, Outlet, RemoteError, sign_out, signed_in }

def:pub layout -> JsxLayout;
