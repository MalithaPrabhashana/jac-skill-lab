impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has problem: str = "";

    async can with entry {
        if await signed_in_as() != "" {
            navigate("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks = await sign_in_asks();
            actions = [a for a in asks.actions if a.name == mode];
            if len(actions) == 0 {
                problem = "Signing in isn't available right now.";
            } else {
                await sign_in_with(
                    actions[0], {"username": username.strip(), "password": password}
                );
                window.location.assign("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    def pick(next: str) {
        mode = next;
        problem = "";
    }

    return <section className="auth">
        <div className="card auth-card">
            <h1>{"Welcome back" if mode == "login" else "Make your larder"}</h1>
            <p className="muted">Keep your recipes, cost every dish, plan the week.</p>
            <div className="seg">
                <button
                    className={"seg-btn" + (" on" if mode == "login" else "")}
                    onClick={lambda { pick("login"); }}
                >Log in</button>
                <button
                    className={"seg-btn" + (" on" if mode == "register" else "")}
                    onClick={lambda { pick("register"); }}
                >Sign up</button>
            </div>
            <form onSubmit={submit} className="stack">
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
                {<p className="hint">At least 8 characters.</p> if mode == "register" else None}
                {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
                <button type="submit" className="btn primary" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating account…")
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </section>;
}
