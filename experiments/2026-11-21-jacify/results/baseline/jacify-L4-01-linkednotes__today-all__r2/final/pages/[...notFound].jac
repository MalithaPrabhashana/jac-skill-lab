"""Any unmatched path falls back to the notes list."""

import from "@jac/runtime" { Navigate }

def:pub NotFound -> JsxPage {
    <Navigate to="/notes" replace={True} />
}
