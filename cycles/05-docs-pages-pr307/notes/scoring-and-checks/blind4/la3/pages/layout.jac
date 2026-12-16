"""The frame around every page: the top bar with its links, the cook's name and sign out, and the sign-in guard."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_as, sign_out }

def NavItem(to: str, label: str, path: str) -> JsxElement;

def:pub layout -> JsxLayout;
