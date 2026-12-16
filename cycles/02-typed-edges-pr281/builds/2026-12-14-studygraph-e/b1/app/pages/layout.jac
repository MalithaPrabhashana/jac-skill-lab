"""The frame around every page: the sign-in screen for visitors, else the sidebar of courses beside the page."""

import from "@jac/runtime" { Outlet, RemoteError, navigate, sign_out, signed_in_as, useLocation }

def saved_theme -> str;

def course_in(path: str) -> str;

def:pub layout -> JsxLayout;
