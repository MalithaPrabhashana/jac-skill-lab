import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/summaries" replace={True} />
}
