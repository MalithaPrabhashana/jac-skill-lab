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

    async def handleSubmit {
        error = "";
        if isSignUp {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1>Shared Inbox</h1>
        <div style={{"marginBottom": "1rem"}}>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}
            />
            <input
                type="password"
                placeholder="Password (8+ chars)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
            <button
                onClick={lambda { isSignUp = False; handleSubmit(); }}
                style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
            >
                Log in
            </button>
            <button
                onClick={lambda { isSignUp = True; handleSubmit(); }}
                style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
            >
                Sign up
            </button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
