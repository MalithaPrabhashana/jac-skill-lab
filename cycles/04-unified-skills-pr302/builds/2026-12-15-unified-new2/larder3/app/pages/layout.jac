"""The frame around every page: the bar of links, the theme switch, who is signed in, and the page below."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_as, sign_out }

def:pub layout -> JsxLayout;
