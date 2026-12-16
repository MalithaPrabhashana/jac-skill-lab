"""The frame around every page: the sign-in gate, the top bar with its links, the theme switch and logging out."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_account, useLocation }

def:pub layout -> JsxLayout;
