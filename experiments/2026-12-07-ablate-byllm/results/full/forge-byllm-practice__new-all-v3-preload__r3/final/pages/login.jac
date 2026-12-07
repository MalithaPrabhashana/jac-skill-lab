import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() { nav("/"); }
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

    <div style={{ maxWidth: "400px", margin: "2rem auto", padding: "2rem", border: "1px solid #ddd", borderRadius: "8px" }}>
        <h1 style={{ marginBottom: "2rem", textAlign: "center" }}>Briefly</h1>
        <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "0.5rem", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "0.5rem", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <div style={{ display: "flex", gap: "1rem" }}>
                <button onClick={lambda { signUp(); }} style={{ flex: 1, padding: "0.75rem", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Sign up</button>
                <button onClick={lambda { logIn(); }} style={{ flex: 1, padding: "0.75rem", backgroundColor: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Log in</button>
            </div>
            {error and <p style={{ color: "red", textAlign: "center" }}>{error}</p>}
        </div>
    </div>
}
