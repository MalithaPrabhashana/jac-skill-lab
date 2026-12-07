import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def signUp {
        loading = True;
        error = "";
        if len(username) < 3 {
            error = "Username must be at least 3 characters";
            loading = False;
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            loading = False;
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            loading = False;
            return;
        }
        await logIn();
    }

    async def logIn {
        loading = True;
        error = "";
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            loading = False;
            return;
        }
        loading = False;
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h2>Welcome to Trip Planner</h2>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Username:</label>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Password:</label>
            <input
                type="password"
                placeholder="Password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
            />
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} disabled={loading} style={{"flex": "1"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={loading} style={{"flex": "1"}}>Log in</button>
        </div>
    </div>
}
