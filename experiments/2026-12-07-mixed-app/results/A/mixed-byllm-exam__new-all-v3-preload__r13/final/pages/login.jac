import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h2>{"Sign Up" if isSignup else "Log In"}</h2>
        <div style={{"marginBottom": "1rem"}}>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
            />
            <input
                type="password"
                placeholder="Password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "boxSizing": "border-box"}}
            />
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
            <button onClick={lambda {
                if isSignup { signUp(); } else { logIn(); }
            }} style={{"flex": "1", "padding": "0.5rem"}}>
                {"Sign Up" if isSignup else "Log In"}
            </button>
            <button onClick={lambda { isSignup = not isSignup; error = ""; }} style={{"flex": "1", "padding": "0.5rem"}}>
                {"Have account?" if isSignup else "Need account?"}
            </button>
        </div>
    </div>
}
