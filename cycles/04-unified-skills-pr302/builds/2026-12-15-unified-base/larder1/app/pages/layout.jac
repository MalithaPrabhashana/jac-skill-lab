"""The frame around every page: the top bar with its links, the theme switch and sign out, and the sign-in guard."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
