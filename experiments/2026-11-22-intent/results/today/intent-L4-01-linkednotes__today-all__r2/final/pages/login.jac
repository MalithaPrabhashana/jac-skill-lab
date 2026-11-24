import from "@jac/runtime" { jacLogin, useNavigate, Link }

def:pub LoginPage -> JsxPage {
    has email: str = "";
    has password: str = "";
    has error: str = "";
    has loading: bool = False;

    nav = useNavigate();

    async def handleLogin {
        error = "";
        loading = True;
        ok: bool = False;
        ok = await jacLogin(email, password);
        loading = False;
        if ok {
            nav("/notes");
        } else {
            error = "Invalid email or password.";
        }
    }

    <div className="auth-page">
        <div className="auth-card">
            <h1>Welcome back</h1>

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

            <button className="btn-primary" onClick={handleLogin} disabled={loading}>
                {"Log in" if not loading else "Logging in..."}
            </button>

            <p className="auth-switch">No account? <Link to="/signup">Sign up</Link></p>
        </div>
    </div>
}
