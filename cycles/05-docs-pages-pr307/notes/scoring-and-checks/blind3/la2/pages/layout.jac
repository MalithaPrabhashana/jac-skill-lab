"""The frame of every page: sign-in when no one is signed in, else the top bar with its links and the page below."""

import from "@jac/runtime" { Link, Outlet, signed_in_account, sign_out, useLocation }

def:pub layout -> JsxLayout;
