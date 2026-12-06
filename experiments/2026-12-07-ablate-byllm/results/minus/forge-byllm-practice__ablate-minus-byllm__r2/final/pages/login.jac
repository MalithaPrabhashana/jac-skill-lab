import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1>Briefly</h1>
        <p>Summarize your emails, articles, and notes</p>

        <div style={{"border": "1px solid #ddd", "padding": "20px", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>

            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "15px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>

            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "10px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "10px", "background": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log in
                </button>
            </div>

            {error and <p style={{"color": "red", "marginTop": "15px"}}>{error}</p>}
        </div>
    </div>
}
