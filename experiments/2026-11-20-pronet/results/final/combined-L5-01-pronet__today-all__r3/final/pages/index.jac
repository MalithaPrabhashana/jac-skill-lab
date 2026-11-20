import from "@jac/runtime" { Navigate }

def:pub HomeRedirect -> JsxPage {
    <Navigate to="/people" replace={True} />
}
