"""Pronet - / redirects to /people."""

import from "@jac/runtime" { Navigate }

def:pub Index() -> JsxPage {
    <Navigate to="/people" replace={True} />
}
