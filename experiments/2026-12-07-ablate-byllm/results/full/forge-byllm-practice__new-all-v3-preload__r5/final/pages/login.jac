import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{"maxWidth": "400px", "margin": "100px auto", "padding": "30px", "border": "1px solid #ccc", "borderRadius": "8px", "backgroundColor": "#fafafa"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px", "fontSize": "28px"}}>Briefly</h1>

        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
        />
        <input
            placeholder="Password"
            type="password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "20px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
        />

        <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
            <button
                onClick={lambda { isSignUp = False; signUp(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
            >Sign up</button>
            <button
                onClick={lambda { isSignUp = True; logIn(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
            >Log in</button>
        </div>

        {error and <p style={{"color": "#dc3545", "marginTop": "15px", "textAlign": "center", "fontSize": "14px"}}>{error}</p>}
    </div>
}
