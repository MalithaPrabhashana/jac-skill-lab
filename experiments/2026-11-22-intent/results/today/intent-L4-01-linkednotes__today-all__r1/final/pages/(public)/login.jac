import from "@jac/runtime" { Link, useNavigate, jacLogin }

def:pub LoginPage -> JsxPage {
    has email: str = "",
        password: str = "",
        error: str = "",
        submitting: bool = False;

    nav = useNavigate();

    async def handleSubmit(e: any) {
        e.preventDefault();
        ok: bool = False;
        error = "";
        submitting = True;
        try {
            ok = await jacLogin(email, password);
            if ok {
                nav("/notes");
            } else {
                error = "Incorrect email or password.";
            }
        } except Exception {
            error = "Something went wrong logging in.";
        }
        submitting = False;
    }

    <div className="auth-page">
        <div className="card auth-card">
            <h2>Log in</h2>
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
                    {"Logging in..." if submitting else "Log in"}
                </button>
            </form>
            <p className="muted" style={{"marginTop": "14px"}}>
                No account? <Link to="/signup">Sign up</Link>
            </p>
        </div>
    </div>
}
