import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from store { ensure_user }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    can with entry {
        if jacIsLoggedIn() {
            # Already logged in, shouldn't be here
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

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        result: bool = False;
        result = await ensure_user(username);
        if not result {
            error = "Failed to initialize user";
            return;
        }
    }

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "1rem"}}>
        <h2>Team Inbox</h2>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "0.5rem"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "0.5rem"}}
            />
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "0.5rem"}}
            />
            <button onClick={lambda { signUp(); }} style={{"padding": "0.5rem"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"padding": "0.5rem"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
