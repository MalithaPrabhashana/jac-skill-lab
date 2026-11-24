import from "@jac/runtime" { useNavigate, jacSignup, jacLogin, SignupResult }
import from components.text_field { TextField }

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
        nav("/topics");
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
        <h1>Sign in</h1>
        <TextField value={username} placeholder="Username" onChange={lambda (v: str) { username = v; }}/>
        <TextField value={password} placeholder="Password" kind="password"
            onChange={lambda (v: str) { password = v; }}/>
        <button onClick={lambda { logIn(); }}>Log in</button>
        <button onClick={lambda { signUp(); }}>Sign up</button>
        {error and <p>{error}</p>}
    </div>
}
