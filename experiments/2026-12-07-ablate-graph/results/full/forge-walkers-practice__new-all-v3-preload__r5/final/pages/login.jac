import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1 style={{"textAlign": "center"}}>Trip Planner</h1>
        <div style={{"border": "1px solid #ccc", "padding": "20px", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "15px", "boxSizing": "border-box"}}/>
            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>
                    Log in
                </button>
            </div>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>
    </div>
}
