import from "@jac/runtime" { Navigate }

def:pub HomeRedirect -> JsxPage {
    return <Navigate to="/people" replace={True} />;
}
