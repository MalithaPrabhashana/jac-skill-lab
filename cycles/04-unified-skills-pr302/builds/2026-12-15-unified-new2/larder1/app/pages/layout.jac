"""The frame of every page: the bar of links, who is signed in, and the guard that sends strangers to sign in."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
