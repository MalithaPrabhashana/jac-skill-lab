import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;
    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username.strip(), password.strip());
        if not ok {
            error = "Login failed";
            return;
        }
        localStorage.setItem("username", username.strip());
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username.strip(), password.strip());
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "4rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>📖 Recipe Box</h1>
        
        <div style={{"display": "flex", "gap": "1rem", "marginBottom": "2rem"}}>
            <button 
                onClick={lambda { isSignup = False; error = ""; }}
                style={{"flex": "1", "padding": "0.5rem", "border": "none", "backgroundColor": isSignup if "#e0e0e0" else "#333", "color": isSignup if "#000" else "white", "cursor": "pointer", "borderRadius": "4px"}}
            >
                Log In
            </button>
            <button 
                onClick={lambda { isSignup = True; error = ""; }}
                style={{"flex": "1", "padding": "0.5rem", "border": "none", "backgroundColor": isSignup if "#333" else "#e0e0e0", "color": isSignup if "white" else "#000", "cursor": "pointer", "borderRadius": "4px"}}
            >
                Sign Up
            </button>
        </div>

        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            <input 
                placeholder="Username" 
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}
            />
            <input 
                placeholder="Password" 
                type="password" 
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}
            />
            {error and <p style={{"color": "#ff6b6b", "margin": "0", "fontSize": "0.9rem"}}>{error}</p>}
            <button 
                onClick={lambda { isSignup if signUp() else logIn(); }}
                style={{"padding": "0.75rem", "backgroundColor": "#333", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer", "fontWeight": "bold"}}
            >
                {isSignup if "Sign Up" else "Log In"}
            </button>
        </div>
    </div>
}
