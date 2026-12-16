"""The frame around every page: the top bar, the theme switch, and the sign-in screen for someone not signed in."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
