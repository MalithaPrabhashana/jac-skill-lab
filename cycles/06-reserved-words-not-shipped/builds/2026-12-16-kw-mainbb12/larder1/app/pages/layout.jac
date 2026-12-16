"""The frame around every page: the bar with links, the theme switch and logging out, or the sign-in form."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as }

def:pub layout -> JsxLayout;
