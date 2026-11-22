import from "@jac/runtime" { SignupResult, jacSignup, jacLogin, useNavigate, Link }

def:pub SignupPage -> JsxPage {
    has email: str = "";
    has password: str = "";
    has error: str = "";
    has loading: bool = False;

    nav = useNavigate();

    async def handleSignup -> None {
        error = "";
        loading = True;
        signup_result: SignupResult | None = None;
        login_ok: bool = False;

        signup_result = await jacSignup(email, password);
        if not signup_result.success {
            loading = False;
            error = signup_result.error or "Could not sign up.";
            return;
        }

        login_ok = await jacLogin(email, password);
        loading = False;
        if login_ok {
            nav("/notes");
        } else {
            error = "Signed up, but automatic login failed. Please log in.";
        }
    }

    <div className="auth-page">
        <div className="auth-card">
            <h1>Create your account</h1>

            <label className="field-label">Email</label>
            <input
                type="email"
                value={email}
                onChange={lambda (e: ChangeEvent) { email = e.target.value; }}
            />

            <label className="field-label">Password</label>
            <input
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            />

            {if error != "" { <p className="form-error">{error}</p> }}

            <button className="btn-primary" onClick={handleSignup} disabled={loading}>
                {"Sign up" if not loading else "Signing up..."}
            </button>

            <p className="auth-switch">Already have an account? <Link to="/login">Log in</Link></p>
        </div>
    </div>
}
