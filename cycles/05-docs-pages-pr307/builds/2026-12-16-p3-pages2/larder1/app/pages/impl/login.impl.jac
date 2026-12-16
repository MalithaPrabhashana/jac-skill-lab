impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has repeat: str = "";
    has error: str = "";
    has busy: bool = False;

    async can with entry {
        if await signed_in() {
            navigate("/");
        }
    }

    def pick(m: str) {
        mode = m;
        error = "";
    }

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and password != repeat {
            error = "The two passwords are not the same.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks = await sign_in_asks();
            ways = [a for a in asks.actions if a.name == mode];
            if len(ways) == 0 {
                error = "This server does not offer that way of signing in.";
            } else {
                await sign_in_with(ways[0], {"username": username.strip(), "password": password});
                navigate("/");
            }
        } except RemoteError as failure {
            error = failure.detail;
        }
        busy = False;
    }

    signing_up = mode == "register";
    return <div className="auth">
        <section className="card auth-card">
            <div className="brand"><span
                    className="brand-mark"
                    aria-hidden="true"
                >L</span>Larder</div>
            <h1>{"Create your larder" if signing_up else "Welcome back"}</h1>
            <p className="muted">Keep your recipes, know what they cost and what's in them.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={not signing_up}
                    className={"" if signing_up else "on"}
                    onClick={lambda { pick("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={signing_up}
                    className={"on" if signing_up else ""}
                    onClick={lambda { pick("register"); }}
                >Sign up</button>
            </div>
            <form className="form" onSubmit={submit}>
                <label>Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                <label>Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if signing_up else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<label>Repeat password
                    <input
                        name="repeat"
                        type="password"
                        autoComplete="new-password"
                        value={repeat}
                        onInput={lambda (e: any) { repeat = e.target.value; }}
                    /></label>
                    if signing_up
                    else None}
                {<p
                    className="muted small"
                >At least 8 characters. Usernames use letters, digits, '.', '_' or '-'.</p>
                    if signing_up
                    else None}
                <ErrorNote message={error} />
                <button className="primary" type="submit" disabled={busy}>
                    {"Please wait…" if busy else ("Create account" if signing_up else "Log in")}
                </button>
            </form>
        </section>
    </div>;
}
