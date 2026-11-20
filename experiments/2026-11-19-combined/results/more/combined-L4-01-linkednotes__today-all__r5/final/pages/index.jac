"""Root path: send the visitor on to /notes."""

import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/notes" replace={True} />
}
