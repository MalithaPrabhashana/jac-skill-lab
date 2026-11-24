import from "@jac/runtime" { SignupResult, jacSignup, jacLogin, jacIsLoggedIn, Navigate, Link, useNavigate }

def:pub SignupPage -> JsxPage {
    has email: str = "", password: str = "", error: str = "", submitting: bool = False;

    nav = useNavigate();

    async def handleSubmit {
        error = "";
        submitting = True;
        signup_result: SignupResult | None = None;
        login_ok: bool = False;

        signup_result = await jacSignup(email, password);
        if not signup_result.success {
            submitting = False;
            error = signup_result.error or "Could not create account.";
            return;
        }

        login_ok = await jacLogin(email, password);
        submitting = False;
        if not login_ok {
            error = "Account created, but logging in failed. Try logging in from the login page.";
            return;
        }
        nav("/notes");
    }

    if jacIsLoggedIn() {
        return <Navigate to="/notes" replace={True} />;
    }

    <div className="auth-card stack">
        <h1 className="page-title">Sign up</h1>
        {if len(error) > 0 {
            <p className="error-text">{error}</p>
        }}
        <input className="input" placeholder="Email" value={email}
               onChange={lambda (e: ChangeEvent) { email = e.target.value; }} />
        <input className="input" type="password" placeholder="Password (min 8 characters)" value={password}
               onChange={lambda (e: ChangeEvent) { password = e.target.value; }} />
        <button className="btn btn-primary" disabled={submitting} onClick={handleSubmit}>
            {"Creating account..." if submitting else "Sign up"}
        </button>
        <p className="muted small">Already have an account? <Link to="/login">Log in</Link></p>
    </div>
}
