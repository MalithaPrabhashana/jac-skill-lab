import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    return <Navigate to="/decks" replace={True}/>;
}
