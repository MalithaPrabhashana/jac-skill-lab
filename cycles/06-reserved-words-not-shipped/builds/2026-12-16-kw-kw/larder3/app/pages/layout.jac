"""The frame around every page: the bar of sections, the theme switch, signing out, and the way to sign in."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
