import from "@jac/runtime" { Navigate }

def:pub HomeRedirect -> JsxPage {
    <Navigate to="/decks" replace={True} />
}
