"""The frame around every page: the bar of links, who is signed in, the theme switch, and the page below."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_as, sign_out }

def:pub layout -> JsxLayout;
