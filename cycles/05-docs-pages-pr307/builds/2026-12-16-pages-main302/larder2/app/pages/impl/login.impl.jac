impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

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
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "This server does not offer that way of signing in.";
            } else {
                given = {"username": username.strip(), "password": password};
                if mode == "register" and email.strip() != "" {
                    given = {
                        "username": username.strip(),
                        "password": password,
                        "email": email.strip(),
                    };
                }
                await sign_in_with(picked[0], given);
                navigate("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    def choose(to: str) {
        mode = to;
        problem = "";
    }

    registering = mode == "register";
    return <section className="auth">
        <div className="auth-card">
            <h1>{"Create your larder" if registering else "Welcome back"}</h1>
            <p className="muted">
                {"Keep your recipes, their costs and allergens in one place."
                    if registering
                    else "Log in to your recipes and week plan."}
            </p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={not registering}
                    className={"tab" if registering else "tab active"}
                    onClick={lambda { choose("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={registering}
                    className={"tab active" if registering else "tab"}
                    onClick={lambda { choose("register"); }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">
                    <span>Username</span>
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                    {<small
                        className="muted"
                    >3 to 32 lowercase letters, digits, '.', '_' or '-'.</small>
                        if registering
                        else None}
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
                    if registering
                    else None}
                <label className="field">
                    <span>Password</span>
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if registering else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<small className="muted">At least 8 characters.</small>
                        if registering
                        else None}
                </label>
                {<ErrorBox message={problem} /> if problem != "" else None}
                <button type="submit" className="btn btn-primary" disabled={busy}>
                    {("Creating…" if registering else "Logging in…")
                        if busy
                        else ("Create account" if registering else "Log in")}
                </button>
            </form>
        </div>
    </section>;
}
