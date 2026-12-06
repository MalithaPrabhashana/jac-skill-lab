import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div className="login-container">
        <h1>📔 My Journal</h1>
        <div className="login-form">
            <input placeholder="Username"
                value={username}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                className="input-field"/>
            <input placeholder="Password (8+ characters)"
                type="password"
                value={password}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                className="input-field"/>
            <div className="button-group">
                <button onClick={lambda { signUp(); }} disabled={loading} className="btn btn-primary">
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} disabled={loading} className="btn btn-success">
                    Log in
                </button>
            </div>
            {error and <p className="error">{error}</p>}
        </div>
    </div>
}
