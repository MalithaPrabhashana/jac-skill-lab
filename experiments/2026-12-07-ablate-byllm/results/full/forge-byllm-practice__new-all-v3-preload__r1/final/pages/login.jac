import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSigningUp: bool = False;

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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h2>{isSigningUp if "Sign Up" else "Log In"}</h2>
        <form onSubmit={lambda (e: FormEvent) {
            e.preventDefault();
            if isSigningUp { signUp(); } else { logIn(); }
        }} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px"}}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px"}}
            />
            <button type="submit" style={{"padding": "10px", "fontSize": "16px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                {isSigningUp if "Sign Up" else "Log In"}
            </button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <p style={{"textAlign": "center", "marginTop": "20px"}}>
            <button onClick={lambda { isSigningUp = not isSigningUp; error = ""; }} style={{"background": "none", "border": "none", "color": "#007bff", "cursor": "pointer", "textDecoration": "underline"}}>
                {isSigningUp if "Back to login" else "Need an account? Sign up"}
            </button>
        </p>
    </div>
}
