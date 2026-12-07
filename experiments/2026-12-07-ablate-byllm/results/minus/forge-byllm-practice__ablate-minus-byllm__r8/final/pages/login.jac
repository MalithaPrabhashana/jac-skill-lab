import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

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

    async def handleSubmit {
        error = "";
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        if isSignup {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handleSubmit(); }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "margin": "10px 0"}}
            />
            <input
                placeholder="Password (8+ chars)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "margin": "10px 0"}}
            />
            <button
                type="submit"
                style={{"width": "100%", "padding": "10px", "margin": "10px 0"}}
            >
                {isSignup and "Sign up"} {not isSignup and "Log in"}
            </button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <button
            onClick={lambda { isSignup = not isSignup; error = ""; }}
            style={{"width": "100%", "padding": "10px"}}
        >
            {isSignup and "Have an account? Log in"} {not isSignup and "Need an account? Sign up"}
        </button>
    </div>
}
