"""The layout around every page: the top bar with its links, the signed-in user, the theme switch and log out."""

import from "@jac/runtime" { Link, Navigate, Outlet, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
