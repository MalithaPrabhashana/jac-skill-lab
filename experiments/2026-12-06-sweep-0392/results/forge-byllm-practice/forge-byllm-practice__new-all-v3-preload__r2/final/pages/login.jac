import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();
    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1>Briefly</h1>
        <p>Summarize text, keep it organized.</p>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); logIn(); }} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px"}}/>
            <input placeholder="Password (min 8 chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px"}}/>
            <div style={{"display": "flex", "gap": "10px"}}>
                <button type="button" onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>Sign up</button>
                <button type="submit" style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>Log in</button>
            </div>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
