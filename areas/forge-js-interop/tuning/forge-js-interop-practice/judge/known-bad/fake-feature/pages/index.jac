import from "@jac/runtime" { Navigate }

def:pub Home -> JsxPage {
    <Navigate to="/workouts" replace={True} />
}
