import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "react-router-dom" { useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>📔 My Journal</h1>

        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "14px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "20px"}}>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "14px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#51cf66", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#4dabf7", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                Log in
            </button>
        </div>

        {error and <p style={{"color": "#ff6b6b", "textAlign": "center"}}>{error}</p>}
    </div>
}
