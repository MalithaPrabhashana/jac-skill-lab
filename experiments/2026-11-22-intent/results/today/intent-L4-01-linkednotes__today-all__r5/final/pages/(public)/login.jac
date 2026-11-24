import from "@jac/runtime" { jacLogin, useNavigate, Link }

def:pub LoginPage -> JsxPage {
    has email: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        error = "";
        loading = True;
        ok: bool = False;
        try {
            ok = await jacLogin(email, password);
        } except Exception {
            ok = False;
        }
        loading = False;
        if ok {
            nav("/notes");
        } else {
            error = "Invalid email or password.";
        }
    }

    <div className="auth-page">
        <form className="card auth-card stack-sm" onSubmit={handleSubmit}>
            <h1 className="title">Log in to LinkedNotes</h1>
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
                placeholder="Password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            />
            <button type="submit" disabled={loading} className="btn">
                {"Logging in..." if loading else "Log in"}
            </button>
            <p className="text-sm text-muted">
                No account? <Link to="/signup">Sign up</Link>
            </p>
        </form>
    </div>
}
