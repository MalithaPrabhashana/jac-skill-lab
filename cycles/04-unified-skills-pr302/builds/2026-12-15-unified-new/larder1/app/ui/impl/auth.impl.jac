impl AuthForm(onDone: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            error = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            chosen: any = None;
            for a in asks.actions {
                if a.name == mode {
                    chosen = a;
                }
            }
            if chosen is None {
                error = "This server does not offer that way of signing in.";
            } else {
                given: dict[str, str] = {
                    "username": username.strip().lower(),
                    "password": password,
                };
                if mode == "register" and email.strip() != "" {
                    given = {**given, "email": email.strip()};
                }
                await sign_in_with(chosen, given);
                who = await signed_in_as();
                password = "";
                onDone(who);
            }
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    def choose_mode(to: str) {
        mode = to;
        error = "";
    }

    return <div className="auth-wrap">
        <form className="card auth" onSubmit={submit}>
            <div className="brand big"><span className="logo">◐</span> Larder</div>
            <p className="muted">Your recipes, what they cost, and what is in them.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    className={"tab" + (" on" if mode == "login" else "")}
                    onClick={lambda { choose_mode("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    className={"tab" + (" on" if mode == "register" else "")}
                    onClick={lambda { choose_mode("register"); }}
                >Sign up</button>
            </div>
            <label className="field">
                <span>Username</span>
                <input
                    name="username"
                    autoComplete="username"
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                />
            </label>
            {<label className="field">
                <span>Email <em className="muted">(optional)</em></span>
                <input
                    name="email"
                    type="email"
                    autoComplete="email"
                    value={email}
                    onInput={lambda (e: any) { email = e.target.value; }}
                />
            </label>
                if mode == "register"
                else None}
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
            {<p className="notice error" role="alert">{error}</p> if error != "" else None}
            <button className="btn primary wide" type="submit" disabled={busy}>
                {("Creating account…" if mode == "register" else "Logging in…")
                    if busy
                    else ("Create account" if mode == "register" else "Log in")}
            </button>
        </form>
    </div>;
}
