import from "@jac/runtime" { Navigate }

def:pub HomePage -> JsxPage {
    return <Navigate to="/decks" replace={True} />;
}
