"""The frame every page is shown in: the sign-in form until someone is signed in, then the navigation and the page."""

import "../styles/site.css";

import from "@jac/runtime" { Link, Outlet, signed_in, sign_out, signed_in_name }

def:pub layout -> JsxLayout;
