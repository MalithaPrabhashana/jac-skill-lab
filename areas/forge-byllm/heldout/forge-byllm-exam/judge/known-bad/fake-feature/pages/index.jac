import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/entries" replace={True} />
}
