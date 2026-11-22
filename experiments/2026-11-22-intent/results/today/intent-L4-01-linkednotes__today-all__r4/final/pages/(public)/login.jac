import from "@jac/runtime" { jacLogin, jacIsLoggedIn, Navigate, Link, useNavigate }

def:pub LoginPage -> JsxPage {
    has identity: str = "", password: str = "", error: str = "", submitting: bool = False;

    nav = useNavigate();

    async def handleSubmit {
        error = "";
        submitting = True;
        ok: bool = False;
        ok = await jacLogin(identity, password);
        submitting = False;
        if not ok {
            error = "Invalid email/username or password.";
            return;
        }
        nav("/notes");
    }

    if jacIsLoggedIn() {
        return <Navigate to="/notes" replace={True} />;
    }

    <div className="auth-card stack">
        <h1 className="page-title">Log in</h1>
        {if len(error) > 0 {
            <p className="error-text">{error}</p>
        }}
        <input className="input" placeholder="Email or username" value={identity}
               onChange={lambda (e: ChangeEvent) { identity = e.target.value; }} />
        <input className="input" type="password" placeholder="Password" value={password}
               onChange={lambda (e: ChangeEvent) { password = e.target.value; }} />
        <button className="btn btn-primary" disabled={submitting} onClick={handleSubmit}>
            {"Logging in..." if submitting else "Log in"}
        </button>
        <p className="muted small">No account? <Link to="/signup">Sign up</Link></p>
    </div>
}
