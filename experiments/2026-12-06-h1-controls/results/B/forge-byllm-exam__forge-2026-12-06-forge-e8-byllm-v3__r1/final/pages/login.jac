import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "@jac/runtime" { useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h1>Feedback Logger</h1>
        <div style={{"marginBottom": "1rem"}}>
            <div style={{"marginBottom": "0.5rem"}}>
                <label>Username:</label>
                <input placeholder="Username" value={username} style={{"display": "block", "width": "100%", "marginTop": "0.5rem", "padding": "0.5rem"}}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <label>Password:</label>
                <input placeholder="Password" type="password" value={password} style={{"display": "block", "width": "100%", "marginTop": "0.5rem", "padding": "0.5rem"}}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            </div>
        </div>
        <div style={{"marginBottom": "1rem"}}>
            <button onClick={lambda { signUp(); }} style={{"marginRight": "0.5rem", "padding": "0.5rem 1rem"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"padding": "0.5rem 1rem"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
