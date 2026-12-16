"""The layout around every page: the bar with links and the signed-in user, or the sign-in form for a visitor."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_as }

def:pub layout -> JsxLayout;
