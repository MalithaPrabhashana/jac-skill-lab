import from "@jac/runtime" { Navigate }

def:pub IndexPage -> JsxPage {
    <Navigate to="/people" replace={True} />
}
