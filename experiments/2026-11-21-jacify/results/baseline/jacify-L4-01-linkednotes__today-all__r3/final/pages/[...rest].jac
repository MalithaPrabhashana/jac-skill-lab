import from "@jac/runtime" { Navigate }

def:pub NotFound -> JsxPage {
    <Navigate to="/notes" replace={True} />
}
