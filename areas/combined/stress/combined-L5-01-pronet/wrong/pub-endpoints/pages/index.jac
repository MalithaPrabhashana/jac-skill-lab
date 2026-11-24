import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/people" replace={True} />
}
