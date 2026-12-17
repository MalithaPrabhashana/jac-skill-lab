"""The layout around every page: the bar with the app's name and who is signed in, and the page below it."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_as }

def:pub layout -> JsxLayout;
