"""Send "/" into the app."""

import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/notes" replace={True} />
}
