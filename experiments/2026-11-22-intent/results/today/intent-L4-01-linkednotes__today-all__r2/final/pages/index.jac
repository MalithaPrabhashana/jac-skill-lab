import from "@jac/runtime" { jacIsLoggedIn, Link, Navigate }

def:pub Home -> JsxPage {
    if jacIsLoggedIn() {
        return <Navigate to="/notes" replace={True} />;
    }

    <div className="landing">
        <h1>LinkedNotes</h1>
        <p>Write notes, link related ideas together, and ask AI about what you've written.</p>
        <div className="landing-actions">
            <Link to="/signup" className="btn-primary">Get started</Link>
            <Link to="/login">Log in</Link>
        </div>
    </div>
}
