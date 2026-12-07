import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult }
import from store { Feedback }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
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

    <div style={{"maxWidth": "400px", "margin": "0 auto", "paddingTop": "40px"}}>
        <h1>Feedback Log</h1>
        <p>Analyze and track customer feedback</p>

        <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>

            <button onClick={lambda { signUp(); }}
                style={{"width": "48%", "padding": "10px", "marginRight": "4%", "cursor": "pointer", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"width": "48%", "padding": "10px", "cursor": "pointer", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px"}}>
                Log in
            </button>

            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>
    </div>
}
