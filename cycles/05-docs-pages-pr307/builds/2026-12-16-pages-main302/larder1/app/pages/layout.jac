"""The frame around every page: the sign-in screen for a stranger, else the top bar, the theme switch and the page."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as, useLocation }

def NavItem(to: str, label: str, current: str, also: str = "") -> JsxElement;

def:pub layout -> JsxLayout;
