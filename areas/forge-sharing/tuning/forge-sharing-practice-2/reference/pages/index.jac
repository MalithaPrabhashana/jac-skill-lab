import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/lists" replace={True} />
}
