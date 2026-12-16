"""The frame around every page: the sign-in gate, the navigation, the theme switch and log out."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_as, useLocation }

def stored_theme -> str;

def:pub layout -> JsxLayout;
