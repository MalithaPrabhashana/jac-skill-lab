import from "@jac/runtime" { Navigate }

def:pub HomePage -> JsxPage {
    <Navigate to="/people" replace={True} />
}
