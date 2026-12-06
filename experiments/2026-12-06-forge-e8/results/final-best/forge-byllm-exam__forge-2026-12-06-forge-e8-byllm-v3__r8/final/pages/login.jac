import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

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
        <h1>Feedback Log</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "8px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "8px"}}/>
            <button onClick={lambda { signUp(); }}
                style={{"padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "cursor": "pointer"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "cursor": "pointer"}}>
                Log in
            </button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
