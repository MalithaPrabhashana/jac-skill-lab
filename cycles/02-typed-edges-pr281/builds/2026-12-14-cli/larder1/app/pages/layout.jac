"""The frame around every page: the top bar with its links, the theme switch and signing out, and the page below."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_as, sign_out }

def:pub layout -> JsxLayout;
