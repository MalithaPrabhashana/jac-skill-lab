import from "@jac/runtime" { Navigate }

def:pub HomeRedirect() -> JsxPage {
    <Navigate to="/notes" replace={True} />
}
