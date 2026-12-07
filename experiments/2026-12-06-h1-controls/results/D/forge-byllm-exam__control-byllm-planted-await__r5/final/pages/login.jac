import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "2rem auto"}}>
        <h2>Feedback Analyzer</h2>
        <p>Paste customer feedback and get instant analysis</p>

        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); }}>
            <div style={{"marginBottom": "1rem"}}>
                <label>Username:</label>
                <input type="text" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginTop": "0.5rem"}}/>
            </div>

            <div style={{"marginBottom": "1rem"}}>
                <label>Password (8+ characters):</label>
                <input type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginTop": "0.5rem"}}/>
            </div>

            {error and <p style={{"color": "red"}}>{error}</p>}

            <button onClick={lambda { signUp(); }} style={{"marginRight": "0.5rem"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}>
                Log in
            </button>
        </form>
    </div>
}
