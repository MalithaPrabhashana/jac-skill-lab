"""The frame around every page: the sign-in gate, the bar of links, the theme switch and logging out."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_as }
import from js { JsNull }

def:pub layout -> JsxLayout;
