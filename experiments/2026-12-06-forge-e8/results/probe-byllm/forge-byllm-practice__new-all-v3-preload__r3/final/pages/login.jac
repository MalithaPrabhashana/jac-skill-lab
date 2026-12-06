import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has mode: str = "login";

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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1 style={{"textAlign": "center"}}>📝 Briefly</h1>
        <p style={{"textAlign": "center", "color": "#666"}}>Summarize text with AI</p>

        <div style={{"backgroundColor": "#f9f9f9", "padding": "30px", "borderRadius": "8px"}}>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Username</label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                />
            </div>

            <div style={{"marginBottom": "20px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Password</label>
                <input
                    type="password"
                    placeholder="Min 8 characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                />
            </div>

            {error and <p style={{"color": "#d32f2f", "marginBottom": "15px"}}>{error}</p>}

            {mode == "login" and <div>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"width": "100%", "padding": "12px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "marginBottom": "10px"}}
                >
                    Log in
                </button>
                <p style={{"textAlign": "center", "color": "#666"}}>
                    New user?
                    <button
                        onClick={lambda { mode = "signup"; error = ""; }}
                        style={{"background": "none", "border": "none", "color": "#2196F3", "cursor": "pointer", "fontWeight": "bold", "marginLeft": "5px"}}
                    >
                        Sign up
                    </button>
                </p>
            </div>}

            {mode == "signup" and <div>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"width": "100%", "padding": "12px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "marginBottom": "10px"}}
                >
                    Sign up
                </button>
                <p style={{"textAlign": "center", "color": "#666"}}>
                    Have an account?
                    <button
                        onClick={lambda { mode = "login"; error = ""; }}
                        style={{"background": "none", "border": "none", "color": "#2196F3", "cursor": "pointer", "fontWeight": "bold", "marginLeft": "5px"}}
                    >
                        Log in
                    </button>
                </p>
            </div>}
        </div>
    </div>
}
