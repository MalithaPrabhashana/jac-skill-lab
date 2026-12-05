import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from store { set_username }

def:pub LoginPage -> JsxPage {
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
        await set_username(username);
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

    <div>
        <h1>{<>"Log In"</> if mode == "login" else <>"Sign Up"</>}</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { if mode == "login" { logIn(); } else { signUp(); } }}>
            {<>"Log In"</> if mode == "login" else <>"Create Account"</>}
        </button>
        <button onClick={lambda { if mode == "login" { mode = "signup"; } else { mode = "login"; } error = ""; }}>
            {<>"Need an account? Sign up"</> if mode == "login" else <>"Have an account? Log in"</>}
        </button>
        {error and <p>{error}</p>}
    </div>
}
