"""todos - Sign up / log in form."""

import from "@jac/runtime" { jacLogin, jacSignup, SignupResult }

def:pub AuthForm(onAuthed: any) -> JsxElement {
    has mode: str = "login",
        username: str = "",
        password: str = "",
        error: str = "";

    def toggleMode {
        mode = "signup" if mode == "login" else "login";
        error = "";
    }

    def submitLabel -> str {
        return "Log In" if mode == "login" else "Sign Up";
    }

    def toggleLabel -> str {
        return "Need an account? Sign up" if mode == "login" else "Have an account? Log in";
    }

    async def submit(e: FormEvent) -> None {
        e.preventDefault();
        error = "";

        if mode == "signup" {
            signup_result: SignupResult | None = None;
            login_ok: bool = False;

            signup_result = await jacSignup(username, password);
            if not signup_result.success {
                error = signup_result.error;
                return;
            }

            login_ok = await jacLogin(username, password);
            if not login_ok {
                error = "Account created. Please log in.";
                mode = "login";
                return;
            }

            onAuthed();
        } else {
            ok: bool = False;

            ok = await jacLogin(username, password);
            if not ok {
                error = "Invalid username or password.";
                return;
            }

            onAuthed();
        }
    }

    <div>
        <h1>To-Dos</h1>
        <form
            onSubmit={submit}
            style={{
                "display": "flex",
                "flexDirection": "column",
                "gap": "0.5rem",
                "marginBottom": "0.75rem"
            }}
        >
            <input
                type="text"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                placeholder="Username"
                style={{
                    "padding": "0.6rem",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            />
            <input
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                placeholder="Password"
                style={{
                    "padding": "0.6rem",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            />
            <button
                type="submit"
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#4CAF50",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "6px",
                    "cursor": "pointer"
                }}
            >
                {submitLabel()}
            </button>
        </form>
        {[
            <p style={{"color": "#c0392b", "marginTop": "0"}}>{error}</p>
        ] if error else []}
        <button
            onClick={toggleMode}
            style={{
                "background": "none",
                "border": "none",
                "color": "#4CAF50",
                "cursor": "pointer",
                "padding": "0",
                "textDecoration": "underline"
            }}
        >
            {toggleLabel()}
        </button>
    </div>
}
