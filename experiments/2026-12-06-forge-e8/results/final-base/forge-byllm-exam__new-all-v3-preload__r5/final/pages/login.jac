import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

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

    containerStyle: dict[str, object] = {"maxWidth": "400px", "margin": "2rem auto"};
    boxStyle: dict[str, object] = {"border": "1px solid #ccc", "padding": "2rem", "borderRadius": "8px"};
    inputStyle: dict[str, object] = {"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"};
    buttonStyle: dict[str, object] = {"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem"};
    buttonAltStyle: dict[str, object] = {"width": "100%", "padding": "0.5rem", "background": "#f0f0f0"};
    errorStyle: dict[str, object] = {"color": "#cc0000", "marginTop": "1rem"};

    <div style={containerStyle}>
        <h1>Bakery Feedback</h1>
        <div style={boxStyle}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={inputStyle}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={inputStyle}/>
            {mode == "login" and <div>
                <button onClick={lambda { logIn(); }} style={buttonStyle}>Log in</button>
                <button onClick={lambda { mode = "signup"; error = ""; }} style={buttonAltStyle}>Create account</button>
            </div>}
            {mode == "signup" and <div>
                <button onClick={lambda { signUp(); }} style={buttonStyle}>Sign up</button>
                <button onClick={lambda { mode = "login"; error = ""; }} style={buttonAltStyle}>Back to login</button>
            </div>}
            {error and <p style={errorStyle}>{error}</p>}
        </div>
    </div>
}
