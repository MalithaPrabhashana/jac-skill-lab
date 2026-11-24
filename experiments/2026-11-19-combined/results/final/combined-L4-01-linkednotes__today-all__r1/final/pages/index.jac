import from "@jac/runtime" { Navigate }

def:pub Index() -> JsxPage {
    return <Navigate to="/notes" replace={True} />;
}
