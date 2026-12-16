"""The frame around every page: the top bar, the theme switch, logging out, and sending strangers to sign in."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_as, sign_out }

def nav_class(path: str, prefix: str) -> str;

def:pub layout -> JsxLayout;
