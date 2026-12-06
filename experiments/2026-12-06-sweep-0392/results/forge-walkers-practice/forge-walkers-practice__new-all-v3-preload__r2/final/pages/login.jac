import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
        username = "";
        password = "";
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

    <div style={{"fontFamily": "sans-serif", "maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h1>✈️ Trip Planner</h1>
        <p>Plan your routes with the shortest distance between places.</p>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>

            <button onClick={lambda { signUp(); }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"width": "100%", "padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log in
            </button>

            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>
    </div>
}
