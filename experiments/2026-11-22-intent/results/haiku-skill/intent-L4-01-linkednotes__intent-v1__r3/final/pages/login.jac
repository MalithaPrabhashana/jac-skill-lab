import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    async def submit {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
            return;
        }
        error = "";
        if isSignUp {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={dict(maxWidth="400px", margin="100px auto", textAlign="center")}>
        <h1>📝 LinkedNotes</h1>
        <p>Connect your thoughts. Explore relationships. Powered by AI.</p>

        <div style={dict(marginTop="30px", padding="20px", backgroundColor="#f5f5f5", borderRadius="8px")}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(width="100%", padding="10px", marginBottom="10px", fontSize="16px", boxSizing="border-box")}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(width="100%", padding="10px", marginBottom="20px", fontSize="16px", boxSizing="border-box")}/>

            <button onClick={lambda { submit(); }}
                style={dict(width="100%", padding="10px", marginBottom="10px", fontSize="16px", backgroundColor="#007bff", color="white", border="none", borderRadius="4px")}>
                {<>{if isSignUp { "Sign up"; } else { "Log in"; }}</>}
            </button>

            <button onClick={lambda { isSignUp = not isSignUp; error = ""; }}
                style={dict(width="100%", padding="10px", fontSize="16px", backgroundColor="transparent", border="1px solid #ddd", borderRadius="4px")}>
                {<>{if isSignUp { "Have an account? Log in"; } else { "No account? Sign up"; }}</>}
            </button>
        </div>

        {error and <p style={dict(color="red", marginTop="20px")}>{error}</p>}
    </div>
}
