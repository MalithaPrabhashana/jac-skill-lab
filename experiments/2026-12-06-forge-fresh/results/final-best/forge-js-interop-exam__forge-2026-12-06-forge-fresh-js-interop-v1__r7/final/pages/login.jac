import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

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

    container_style: dict[str, object] = {"maxWidth": "400px", "margin": "50px auto", "fontFamily": "sans-serif"};
    form_style: dict[str, object] = {"display": "flex", "flexDirection": "column", "gap": "10px"};
    input_style: dict[str, object] = {"padding": "8px", "fontSize": "16px"};
    btn_style: dict[str, object] = {"padding": "8px", "fontSize": "16px", "cursor": "pointer"};
    error_style: dict[str, object] = {"color": "red"};

    <div style={container_style}>
        <h1>Journal</h1>
        <div style={form_style}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={input_style}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={input_style}/>
            <button onClick={lambda { signUp(); }} style={btn_style}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={btn_style}>Log in</button>
            {error and <p style={error_style}>{error}</p>}
        </div>
    </div>
}
