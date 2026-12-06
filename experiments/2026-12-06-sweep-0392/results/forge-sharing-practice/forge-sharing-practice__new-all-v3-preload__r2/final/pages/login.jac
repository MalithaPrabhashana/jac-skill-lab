import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    async def handleSignup {
        if len(username) < 3 or len(password) < 8 {
            error = "Username min 3 chars, password min 8 chars";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login after signup failed";
            return;
        }
        error = "";
    }

    async def handleLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "fontFamily": "sans-serif"}}>
        <h1>{<span>Sign Up</span> if isSignup else <span>Log In</span>}</h1>
        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
        />
        {error and <p style={{"color": "red"}}>{error}</p>}
        <button
            onClick={lambda {
                if isSignup {
                    handleSignup();
                } else {
                    handleLogin();
                }
            }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "cursor": "pointer"}}
        >
            {<span>Sign Up</span> if isSignup else <span>Log In</span>}
        </button>
        <button
            onClick={lambda { isSignup = not isSignup; error = ""; }}
            style={{"width": "100%", "padding": "10px", "cursor": "pointer", "background": "#f0f0f0"}}
        >
            {<span>Already have an account? Log in</span> if isSignup else <span>Need an account? Sign up</span>}
        </button>
    </div>
}
