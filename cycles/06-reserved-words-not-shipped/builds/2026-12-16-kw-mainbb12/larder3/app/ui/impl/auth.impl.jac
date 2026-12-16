impl AuthScreen(onDone: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            wanted = "register" if mode == "signup" else "login";
            picked = [a for a in asks.actions if a.name == wanted];
            if len(picked) == 0 {
                error = "This server doesn't offer that.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                me = await signed_in_account();
                if me is None {
                    error = "Signing in didn't work. Try again.";
                } else {
                    onDone(me.user);
                }
            }
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    return <div className="auth">
        <div className="card">
            <h1>Larder</h1>
            <p className="muted small" style={{"textAlign": "center", "marginTop": 0}}>
                Your recipes, what they cost, and what's in them.
            </p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "signup"}
                    className={"on" if mode == "signup" else ""}
                    onClick={lambda {
                        mode = "signup";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <form onSubmit={submit}>
                <div className="field">
                    <label htmlFor="auth-user">Username</label>
                    <input
                        id="auth-user"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </div>
                <div className="field">
                    <label htmlFor="auth-pass">Password</label>
                    <input
                        id="auth-pass"
                        type="password"
                        autoComplete={"new-password" if mode == "signup" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<span className="muted small">At least 8 characters.</span>
                        if mode == "signup"
                        else None}
                </div>
                {<div className="notice error" role="alert">{error}</div> if error != "" else None}
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy}
                    style={{"width": "100%", "justifyContent": "center"}}
                >
                    {("Creating account…" if mode == "signup" else "Logging in…")
                        if busy
                        else ("Create account" if mode == "signup" else "Log in")}
                </button>
            </form>
        </div>
    </div>;
}
