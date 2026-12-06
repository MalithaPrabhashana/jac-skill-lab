import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div style={{"maxWidth": "300px", "margin": "50px auto"}}>
        <h1>📔 My Journal</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "10px", "cursor": "pointer", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "10px", "cursor": "pointer", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Log in
                </button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
