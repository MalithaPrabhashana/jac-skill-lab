impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            problem = "A password needs at least 8 characters.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "Signing in isn't available right now.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                window.location.assign("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    def use_mode(to: str) {
        mode = to;
        problem = "";
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <h1>{"Welcome back" if mode == "login" else "Create your larder"}</h1>
            <p className="sub">Keep your recipes, know what they cost, and plan the week.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    className={"on" if mode == "login" else ""}
                    onClick={lambda { use_mode("login"); }}
                >Log in</button>
                <button
                    type="button"
                    className={"on" if mode == "register" else ""}
                    onClick={lambda { use_mode("register"); }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                <label className="field">Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <button type="submit" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating account…")
                        if busy
                        else ("Log in" if mode == "login" else "Sign up")}
                </button>
            </form>
        </div>
    </div>;
}
