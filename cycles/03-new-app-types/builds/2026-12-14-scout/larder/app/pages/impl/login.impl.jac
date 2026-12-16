impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        problem = "";
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            problem = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "This server does not allow that right now.";
                busy = False;
                return;
            }
            given = {"username": username.strip().lower(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(picked[0], given);
            busy = False;
            navigate("/");
        } except RemoteError as err {
            problem = err.detail;
            busy = False;
        }
    }

    def pick_mode(to: str) {
        mode = to;
        problem = "";
    }

    signing_up = mode == "register";

    return <section className="auth">
        <div className="card auth-card">
            <h1>{"Create your larder" if signing_up else "Welcome back"}</h1>
            <p className="muted">
                {"Keep your recipes, know what they cost, and plan your week."
                    if signing_up
                    else "Log in to your recipes and plans."}
            </p>
            <div className="seg">
                <button
                    className={"seg-btn" + (" on" if not signing_up else "")}
                    type="button"
                    onClick={lambda { pick_mode("login"); }}
                >Log in</button>
                <button
                    className={"seg-btn" + (" on" if signing_up else "")}
                    type="button"
                    onClick={lambda { pick_mode("register"); }}
                >Sign up</button>
            </div>
            <form onSubmit={submit} className="stack">
                <label className="field">Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                        placeholder="e.g. sam_cooks"
                    /></label>
                {<label className="field">Email <span className="muted">(optional)</span><input
                        name="email"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    /></label>
                    if signing_up
                    else None}
                <label className="field">Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if signing_up else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {("Creating…" if signing_up else "Logging in…")
                        if busy
                        else ("Sign up" if signing_up else "Log in")}
                </button>
            </form>
        </div>
    </section>;
}
