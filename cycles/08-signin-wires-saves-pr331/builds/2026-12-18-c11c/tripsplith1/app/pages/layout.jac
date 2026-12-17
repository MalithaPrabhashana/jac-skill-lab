"""The frame every page is shown in: the app's name, who is signed in, and the page itself once someone is signed in."""

import from "@jac/runtime" { Link, Outlet, sign_in, sign_out, signed_in, RemoteError }

def:pub layout -> JsxLayout;
