import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage(onDone: Callable[[], None]) -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def logIn {
        isLoading = True;
        error = "";
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        isLoading = True;
        error = "";
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={dict(display="flex", justifyContent="center", alignItems="center", minHeight="100vh", backgroundColor="#f5f5f5")}>
        <div style={dict(backgroundColor="white", padding="2rem", borderRadius="8px", boxShadow="0 2px 10px rgba(0,0,0,0.1)", width="100%", maxWidth="400px")}>
            <h1 style={dict(textAlign="center", marginBottom="2rem", color="#333")}>🗺️ Trip Planner</h1>
            <div style={dict(display="flex", flexDirection="column", gap="1rem")}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={dict(padding="0.75rem", border="1px solid #ddd", borderRadius="4px", fontSize="1rem")}
                />
                <input
                    placeholder="Password (8+ characters)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={dict(padding="0.75rem", border="1px solid #ddd", borderRadius="4px", fontSize="1rem")}
                />
                {error and <p style={dict(color="#ff6b6b", textAlign="center")}>{error}</p>}
                <div style={dict(display="flex", gap="1rem")}>
                    <button
                        onClick={lambda { signUp(); }}
                        disabled={isLoading}
                        style={dict(flex="1", padding="0.75rem", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer" if not isLoading else "not-allowed", opacity="0.7" if isLoading else "1")}
                    >
                        {isLoading and "Loading..." or "Sign up"}
                    </button>
                    <button
                        onClick={lambda { logIn(); }}
                        disabled={isLoading}
                        style={dict(flex="1", padding="0.75rem", backgroundColor="#2196F3", color="white", border="none", borderRadius="4px", cursor="pointer" if not isLoading else "not-allowed", opacity="0.7" if isLoading else "1")}
                    >
                        {isLoading and "Loading..." or "Log in"}
                    </button>
                </div>
            </div>
        </div>
    </div>
}

def:pub login -> JsxPage {
    has onDone: Callable[[], None] = lambda { };
    return <LoginPage onDone={onDone} />;
}
