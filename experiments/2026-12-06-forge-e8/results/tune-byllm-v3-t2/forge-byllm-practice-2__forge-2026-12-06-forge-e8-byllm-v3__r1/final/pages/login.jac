import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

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

    <div style={{"maxWidth": "400px", "margin": "2rem auto"}}>
        <h1>Guest Message Triage</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "0.5rem", "fontSize": "1rem"}}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "0.5rem", "fontSize": "1rem"}}
            />
            <div style={{"display": "flex", "gap": "0.5rem"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
                >Sign up</button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
                >Log in</button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
