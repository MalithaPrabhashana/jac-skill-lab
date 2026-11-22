import from "@jac/runtime" { useNavigate, jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Try a different username, or a password with 8+ characters.";
            return;
        }
        await logIn();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if mode == "signup" {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={{"maxWidth": "360px", "margin": "80px auto", "padding": "32px", "border": "1px solid #ddd", "borderRadius": "12px"}}>
        <h1 style={{"marginTop": "0"}}>ProNet</h1>
        <p style={{"color": "#666"}}>A small professional network.</p>
        <form onSubmit={submit}>
            <input placeholder="Username" value={username} autoComplete="username"
                style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password} autoComplete="current-password"
                style={{"width": "100%", "padding": "8px", "marginBottom": "12px"}}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button type="submit" style={{"width": "100%", "padding": "10px", "marginBottom": "8px"}}>
                {"Sign up" if mode == "signup" else "Log in"}
            </button>
        </form>
        <button
            style={{"background": "none", "border": "none", "color": "#2563eb", "cursor": "pointer", "padding": "0"}}
            onClick={lambda { mode = "login" if mode == "signup" else "signup"; error = ""; }}>
            {"Already have an account? Log in" if mode == "signup" else "New here? Sign up"}
        </button>
        {error and <p style={{"color": "#c00"}}>{error}</p>}
    </div>
}
