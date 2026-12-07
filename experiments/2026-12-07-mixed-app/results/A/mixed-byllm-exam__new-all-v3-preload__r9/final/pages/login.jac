import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub Login -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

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

    async def submit {
        if mode == "signup" {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={dict(maxWidth="400px", margin="50px auto")}>
        <h1>{mode == "login" and "Sign in" or "Create account"}</h1>

        <input
            type="text"
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={dict(width="100%", padding="10px", marginBottom="10px", boxSizing="border-box")}
        />

        <input
            type="password"
            placeholder="Password (8+ characters)"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={dict(width="100%", padding="10px", marginBottom="10px", boxSizing="border-box")}
        />

        <button
            onClick={lambda { submit(); }}
            style={dict(width="100%", padding="10px", marginBottom="10px")}
        >
            {mode == "login" and "Sign in" or "Create account"}
        </button>

        {error and <p style={dict(color="red")}>{error}</p>}

        <p>
            {mode == "login" and
                "Need an account? " or
                "Already have an account? "
            }
            <button
                onClick={lambda { mode = "signup" if mode == "login" else "login"; error = ""; }}
                style={dict(background="none", border="none", color="blue", cursor="pointer", textDecoration="underline")}
            >
                {mode == "login" and "Sign up" or "Sign in"}
            </button>
        </p>
    </div>
}
