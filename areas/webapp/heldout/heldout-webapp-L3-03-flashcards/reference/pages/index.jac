import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/decks" replace={True} />
}
