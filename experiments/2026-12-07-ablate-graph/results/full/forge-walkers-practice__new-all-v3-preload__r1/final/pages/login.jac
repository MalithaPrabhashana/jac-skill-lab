import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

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
        error = "";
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

    <div style={dict(padding="2rem", maxWidth="400px", margin="2rem auto", fontFamily="sans-serif")}>
        <h1>Trip Planner</h1>
        <p style={dict(color="#666")}>Sign up or log in to start planning your trips</p>
        <div style={dict(display="flex", flexDirection="column", gap="1rem")}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(padding="0.75rem", border="1px solid #ddd", borderRadius="4px", fontSize="1rem")}/>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(padding="0.75rem", border="1px solid #ddd", borderRadius="4px", fontSize="1rem")}/>
            <div style={dict(display="flex", gap="0.5rem")}>
                <button onClick={lambda { signUp(); }} disabled={isLoading}
                    style={dict(flex="1", padding="0.75rem", backgroundColor="#27ae60", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="1rem")}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} disabled={isLoading}
                    style={dict(flex="1", padding="0.75rem", backgroundColor="#3498db", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="1rem")}>
                    Log in
                </button>
            </div>
            {error and <p style={dict(color="#e74c3c", fontWeight="bold")}>{error}</p>}
        </div>
    </div>
}
