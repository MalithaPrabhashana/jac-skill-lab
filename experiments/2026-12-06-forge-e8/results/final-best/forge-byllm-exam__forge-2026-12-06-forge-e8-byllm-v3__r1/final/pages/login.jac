import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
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

    <div style={{"maxWidth": "400px", "margin": "100px auto", "padding": "20px", "fontFamily": "sans-serif"}}>
        <h1>Bakery Feedback Analyzer</h1>
        <p style={{"color": "#666"}}>Analyze customer feedback in seconds</p>

        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "background": "#f0f0f0", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #2196F3", "background": "#2196F3", "color": "white", "cursor": "pointer"}}>Log in</button>
        </div>

        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
