"""The layout around every page: it signs the student in, then shows the course sidebar beside the page."""

import from "@jac/runtime" { Outlet, navigate, sign_out, signed_in_as, useLocation }

def:pub layout -> JsxLayout;
