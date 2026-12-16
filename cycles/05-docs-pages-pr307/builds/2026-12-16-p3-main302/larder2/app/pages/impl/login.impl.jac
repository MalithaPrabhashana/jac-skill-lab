impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has problem: str = "";

    async can with entry {
        if (await signed_in_as()) != "" {
            navigate("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        problem = "";
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "This server does not offer that way of signing in.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                navigate("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    def pick(m: str) {
        mode = m;
        problem = "";
    }

    return <section className="auth">
        <div className="card auth-card">
            <h1 className="brand-big">Larder</h1>
            <p
                className="muted"
            >Your recipes, what they cost, what's in them, and the week's shopping.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"tab" + (" on" if mode == "login" else "")}
                    onClick={lambda { pick("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "register"}
                    className={"tab" + (" on" if mode == "register" else "")}
                    onClick={lambda { pick("register"); }}
                >Sign up</button>
            </div>
            <form onSubmit={submit} className="stack">
                <label className="field">
                    <span>Username</span>
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Password</span>
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<p
                    className="hint"
                >Usernames are 3 to 32 letters, digits, '.', '_' or '-'. Passwords need at least 8 characters.</p>
                    if mode == "register"
                    else None}
                <Problem message={problem} />
                <button className="btn primary" type="submit" disabled={busy}>
                    {("Creating account…" if mode == "register" else "Logging in…")
                        if busy
                        else ("Create account" if mode == "register" else "Log in")}
                </button>
            </form>
        </div>
    </section>;
}
