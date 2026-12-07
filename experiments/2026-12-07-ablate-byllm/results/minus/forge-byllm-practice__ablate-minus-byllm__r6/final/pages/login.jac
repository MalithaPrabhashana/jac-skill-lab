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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h1>Briefly</h1>
        <p>Paste articles and get instant summaries.</p>

        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>

            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>

            <button onClick={lambda { signUp(); }}
                style={{"padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Sign up
            </button>

            <button onClick={lambda { logIn(); }}
                style={{"padding": "10px", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log in
            </button>

            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
