"""The frame around every page: the bar with the user's name and log out, and the sign-in guard."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
