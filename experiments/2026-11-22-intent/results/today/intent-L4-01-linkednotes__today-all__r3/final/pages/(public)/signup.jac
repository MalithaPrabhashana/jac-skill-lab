import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate, Link }

def:pub SignupPage -> JsxPage {
    has email: str = "",
        password: str = "",
        error: str = "",
        submitting: bool = False;

    nav = useNavigate();

    async def handleSubmit(e: FormEvent) -> None {
        e.preventDefault();
        if submitting {
            return;
        }
        submitting = True;
        error = "";

        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        try {
            signup_result = await jacSignup(email, password);
            if not signup_result.success {
                error = signup_result.error or "Signup failed.";
                submitting = False;
                return;
            }
            login_ok = await jacLogin(email, password);
            if not login_ok {
                error = "Account created - please log in.";
                submitting = False;
                nav("/login");
                return;
            }
        } except Exception {
            error = "Something went wrong. Please try again.";
            submitting = False;
            return;
        }
        submitting = False;
        nav("/notes");
    }

    <div className="auth-card">
        <h1>Sign up</h1>
        <form onSubmit={handleSubmit}>
            <label>Email
                <input
                    type="email"
                    value={email}
                    onChange={lambda (e: ChangeEvent) { email = e.target.value; }}
                    required={True}
                />
            </label>
            <label>Password
                <input
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    required={True}
                />
            </label>
            {if error {
                <p className="error-text">{error}</p>
            }}
            <button type="submit" disabled={submitting}>
                {"Creating account..." if submitting else "Sign up"}
            </button>
        </form>
        <p>Already have an account? <Link to="/login">Log in</Link></p>
    </div>
}
