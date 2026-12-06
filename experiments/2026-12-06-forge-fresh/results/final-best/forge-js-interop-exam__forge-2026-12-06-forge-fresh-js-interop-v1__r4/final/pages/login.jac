import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1>📔 Journal</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={loading}
                style={{"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={loading}
                style={{"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
            <button onClick={lambda { signUp(); }} disabled={loading}
                style={{"padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                {"Loading..." if loading else "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} disabled={loading}
                style={{"padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                {"Loading..." if loading else "Log in"}
            </button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
