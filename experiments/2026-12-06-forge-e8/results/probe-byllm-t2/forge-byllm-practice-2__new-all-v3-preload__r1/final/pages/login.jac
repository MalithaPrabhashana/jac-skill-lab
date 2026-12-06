import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from store { Message }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def logIn {
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
    }

    async def signUp {
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h2 style={{"textAlign": "center"}}>Guest Message Triage</h2>
        <p style={{"textAlign": "center", "color": "#666"}}>Manage your rental inquiries</p>

        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{"flex": "1", "padding": "10px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "opacity": "0.8"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{"flex": "1", "padding": "10px", "background": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "opacity": "0.8"}}>
                Log in
            </button>
        </div>

        {error and <p style={{"color": "#d32f2f", "marginTop": "15px", "textAlign": "center"}}>{error}</p>}
    </div>
}
