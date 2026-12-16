"""The frame around every page: the sign-in gate, the sidebar of courses, the theme, and the page itself."""

import asyncio;
import from "@jac/runtime" { Outlet, RemoteError, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
