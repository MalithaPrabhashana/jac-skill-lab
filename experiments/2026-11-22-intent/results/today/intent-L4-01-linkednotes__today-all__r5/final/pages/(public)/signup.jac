import from "@jac/runtime" { SignupResult, jacSignup, jacLogin, useNavigate, Link }

def:pub SignupPage -> JsxPage {
    has email: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        error = "";
        loading = True;
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        try {
            signup_result = await jacSignup(email, password);
            if not signup_result.success {
                error = signup_result.error or "Signup failed.";
                loading = False;
                return;
            }
            login_ok = await jacLogin(email, password);
            if not login_ok {
                loading = False;
                nav("/login");
                return;
            }
        } except Exception {
            error = "Something went wrong. Please try again.";
            loading = False;
            return;
        }
        loading = False;
        nav("/notes");
    }

    <div className="auth-page">
        <form className="card auth-card stack-sm" onSubmit={handleSubmit}>
            <h1 className="title">Create your account</h1>
            {if error { <p className="text-error">{error}</p> }}
            <input
                className="field"
                type="email"
                placeholder="Email"
                value={email}
                onChange={lambda (e: ChangeEvent) { email = e.target.value; }}
            />
            <input
                className="field"
                type="password"
                placeholder="Password (min 8 characters)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            />
            <button type="submit" disabled={loading} className="btn">
                {"Creating account..." if loading else "Sign up"}
            </button>
            <p className="text-sm text-muted">
                Already have an account? <Link to="/login">Log in</Link>
            </p>
        </form>
    </div>
}
