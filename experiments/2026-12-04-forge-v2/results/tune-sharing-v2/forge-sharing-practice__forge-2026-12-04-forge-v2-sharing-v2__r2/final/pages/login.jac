import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;

    async def sign_up {
        if not username or not password {
            error = "Please fill in all fields";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = res.error if (res and res.error) else "Sign up failed";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after signup";
            return;
        }
    }

    async def log_in {
        if not username or not password {
            error = "Please fill in all fields";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
    }

    button_disabled = isLoading or not username or not password;
    button_opacity = "0.6" if button_disabled else "1";
    button_text = "..." if isLoading else "Sign up";
    log_button_text = "..." if isLoading else "Log in";

    <div style={{maxWidth: "400px", margin: "4rem auto", padding: "2rem", backgroundColor: "#fff", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{textAlign: "center", marginBottom: "2rem"}}>📄 SharedDocs</h1>

        <div style={{marginBottom: "1rem"}}>
            <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "500"}}>Username</label>
            <input
                placeholder="Choose a username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box"}}
            />
        </div>

        <div style={{marginBottom: "1.5rem"}}>
            <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "500"}}>Password</label>
            <input
                placeholder="8+ characters"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box"}}
            />
        </div>

        {if error { <div style={{padding: "0.75rem", backgroundColor: "#fee", color: "#c33", borderRadius: "4px", marginBottom: "1rem"}}>
            {error}
        </div> }}

        <div style={{display: "flex", gap: "0.5rem"}}>
            <button
                onClick={lambda { sign_up(); }}
                disabled={button_disabled}
                style={{flex: "1", padding: "0.75rem", backgroundColor: "#4CAF50", color: "#fff", border: "none", borderRadius: "4px", opacity: button_opacity}}
            >
                {button_text}
            </button>
            <button
                onClick={lambda { log_in(); }}
                disabled={button_disabled}
                style={{flex: "1", padding: "0.75rem", backgroundColor: "#2196F3", color: "#fff", border: "none", borderRadius: "4px", opacity: button_opacity}}
            >
                {log_button_text}
            </button>
        </div>
    </div>
}
