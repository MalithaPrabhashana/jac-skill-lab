import from "@jac/runtime" { Link, useNavigate, jacSignup, jacLogin, SignupResult }

def:pub SignupPage -> JsxPage {
    has email: str = "",
        password: str = "",
        error: str = "",
        submitting: bool = False;

    nav = useNavigate();

    async def handleSubmit(e: any) {
        e.preventDefault();
        signupResult: SignupResult | None = None;
        loginOk: bool = False;
        error = "";
        submitting = True;
        try {
            signupResult = await jacSignup(email, password);
            if not signupResult.success {
                error = signupResult.error or "Could not create account.";
                submitting = False;
                return;
            }
            loginOk = await jacLogin(email, password);
            if loginOk {
                nav("/notes");
            } else {
                error = "Account created - please log in.";
                nav("/login");
            }
        } except Exception {
            error = "Something went wrong signing up.";
        }
        submitting = False;
    }

    <div className="auth-page">
        <div className="card auth-card">
            <h2>Sign up</h2>
            <form onSubmit={handleSubmit}>
                <div className="field">
                    <label>Email</label>
                    <input
                        type="email"
                        value={email}
                        onChange={lambda (e: any) { email = e.target.value; }}
                        required={True}
                    />
                </div>
                <div className="field">
                    <label>Password</label>
                    <input
                        type="password"
                        value={password}
                        onChange={lambda (e: any) { password = e.target.value; }}
                        required={True}
                    />
                </div>
                {if error { <p className="error-text">{error}</p> }}
                <button type="submit" className="btn-primary" disabled={submitting}>
                    {"Creating account..." if submitting else "Sign up"}
                </button>
            </form>
            <p className="muted" style={{"marginTop": "14px"}}>
                Already have an account? <Link to="/login">Log in</Link>
            </p>
        </div>
    </div>
}
