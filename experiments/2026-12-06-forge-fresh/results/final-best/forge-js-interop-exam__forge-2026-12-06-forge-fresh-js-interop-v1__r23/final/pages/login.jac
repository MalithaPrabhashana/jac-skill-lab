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

    <div style={{"maxWidth": "400px", "margin": "2em auto", "padding": "2em", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h2>Journal Login</h2>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "1em"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={loading}
                style={{"padding": "0.5em", "fontSize": "1em"}}
            />
            <input
                placeholder="Password (8+ chars)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={loading}
                style={{"padding": "0.5em", "fontSize": "1em"}}
            />
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "1em"}}>
                <button onClick={lambda { signUp(); }} disabled={loading} style={{"flex": "1", "padding": "0.5em"}}>Sign up</button>
                <button onClick={lambda { logIn(); }} disabled={loading} style={{"flex": "1", "padding": "0.5em"}}>Log in</button>
            </div>
        </div>
    </div>
}
