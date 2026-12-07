import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/inbox" replace={True} />
}
