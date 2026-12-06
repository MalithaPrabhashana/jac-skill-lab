import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

    async def handleLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def handleSignup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after signup";
            return;
        }
        nav("/");
    }

    <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem", "maxWidth": "400px", "margin": "2rem auto"}}>
        <h1>{"Create Account" if isSignup else "Log In"}</h1>
        <input
            type="text"
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
            style={{"padding": "0.5rem", "fontSize": "1rem"}}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
            style={{"padding": "0.5rem", "fontSize": "1rem"}}
        />
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "0.5rem"}}>
            <button
                onClick={lambda { (handleSignup() if isSignup else handleLogin()); }}
                style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
            >
                {"Sign Up" if isSignup else "Log In"}
            </button>
            <button
                onClick={lambda { isSignup = not isSignup; error = ""; }}
                style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
            >
                {"Have account?" if isSignup else "Need account?"}
            </button>
        </div>
    </div>
}
