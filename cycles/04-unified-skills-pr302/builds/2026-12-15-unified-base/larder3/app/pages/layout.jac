"""The frame around every page: the top bar with its links, the theme switch and log out, or the sign-in form."""

import from "@jac/runtime" { Link, Outlet, RemoteError, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
