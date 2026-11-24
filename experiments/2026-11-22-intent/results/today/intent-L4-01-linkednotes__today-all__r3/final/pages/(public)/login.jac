import from "@jac/runtime" { jacLogin, useNavigate, Link }

def:pub LoginPage -> JsxPage {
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
        ok: bool = False;
        try {
            ok = await jacLogin(email, password);
        } except Exception {
            ok = False;
        }
        submitting = False;
        if ok {
            nav("/notes");
        } else {
            error = "Invalid email or password.";
        }
    }

    <div className="auth-card">
        <h1>Log in</h1>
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
                {"Logging in..." if submitting else "Log in"}
            </button>
        </form>
        <p>No account? <Link to="/signup">Sign up</Link></p>
    </div>
}
