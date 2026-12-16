impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has confirm: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and password != confirm {
            error = "The two passwords don't match.";
            return;
        }
        busy = True;
        try {
            asks: any = await sign_in_asks();
            if asks is None {
                navigate("/");
                return;
            }
            ways = [a for a in asks.actions if a.name == mode];
            if len(ways) == 0 {
                error = "This server doesn't offer that way of signing in.";
            } else {
                await sign_in_with(
                    ways[0], {"username": username.strip().lower(), "password": password}
                );
                navigate("/");
            }
        } except RemoteError as err {
            error = err.detail or "Couldn't reach Larder. Try again.";
        }
        busy = False;
    }

    def pick(next_mode: str) {
        mode = next_mode;
        error = "";
    }

    return <div className="auth-wrap">
        <div className="auth-card card">
            <div className="stack" style={{"gap": "0.25rem", "marginBottom": "1rem"}}>
                <h1><span className="brand-mark" aria-hidden="true">L</span> Larder</h1>
                <p
                    className="muted"
                    style={{"margin": "0"}}
                >Your recipes, what they cost, and what's in them.</p>
            </div>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"active" if mode == "login" else ""}
                    onClick={lambda { pick("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "register"}
                    className={"active" if mode == "register" else ""}
                    onClick={lambda { pick("register"); }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label>Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                {<span
                    className="small muted"
                    style={{"marginTop": "-0.6rem"}}
                >3 to 32 letters, digits, '.', '_' or '-'.</span>
                    if mode == "register"
                    else None}
                <label>Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<label>Repeat password
                        <input
                        name="confirm"
                        type="password"
                        autoComplete="new-password"
                        value={confirm}
                        onInput={lambda (e: any) { confirm = e.target.value; }}
                    /></label>
                    if mode == "register"
                    else None}
                {<span
                    className="small muted"
                    style={{"marginTop": "-0.6rem"}}
                >At least 8 characters.</span>
                    if mode == "register"
                    else None}
                <Notice kind="error" text={error} />
                <button type="submit" disabled={busy}>
                    {<span className="spinner" aria-hidden="true" /> if busy else None}
                    {("Create account" if mode == "register" else "Log in")
                        if not busy
                        else "Please wait…"}
                </button>
            </form>
        </div>
    </div>;
}
