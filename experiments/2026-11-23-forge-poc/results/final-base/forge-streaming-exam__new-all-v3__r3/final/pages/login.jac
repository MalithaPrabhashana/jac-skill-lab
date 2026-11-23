import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{"maxWidth": "300px", "margin": "50px auto", "padding": "20px", "textAlign": "center"}}>
        <h1>Study Stream</h1>
        <p>Ask questions and watch answers stream in.</p>

        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
        />
        <input
            placeholder="Password (8+ chars)"
            type="password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
        />

        <button
            onClick={lambda { signUp(); }}
            style={{"width": "48%", "padding": "10px", "marginRight": "2%"}}
        >
            Sign up
        </button>
        <button
            onClick={lambda { logIn(); }}
            style={{"width": "48%", "padding": "10px"}}
        >
            Log in
        </button>

        {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
    </div>
}
