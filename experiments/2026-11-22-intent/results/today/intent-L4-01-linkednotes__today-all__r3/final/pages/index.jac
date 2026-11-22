import from "@jac/runtime" { Navigate, jacIsLoggedIn }

def:pub HomeRedirect -> JsxPage {
    if jacIsLoggedIn() {
        return <Navigate to="/notes" replace={True} />;
    }
    return <Navigate to="/login" replace={True} />;
}
