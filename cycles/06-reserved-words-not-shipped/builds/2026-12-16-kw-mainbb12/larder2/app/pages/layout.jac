"""The frame around every page: the top bar, the theme switch, and the gate that sends a stranger to log in."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_as, sign_out }

def NavLink(to: str, label: str, path: str) -> JsxElement;

def:pub layout -> JsxLayout;
