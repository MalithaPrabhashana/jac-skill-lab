"""The layout around every page: the top bar with its links, the theme switch and signing out."""

import from "@jac/runtime" { Link, Outlet, navigate, signed_in_as, sign_out, useLocation }

def Tab(to: str, label: str, path: str) -> JsxElement;

def:pub layout -> JsxLayout;
