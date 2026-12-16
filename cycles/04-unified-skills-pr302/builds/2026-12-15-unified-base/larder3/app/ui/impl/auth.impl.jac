impl AuthPanel(onDone: Callable[[], any]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            wanted = "register" if mode == "signup" else "login";
            action: any = None;
            for a in asks.actions {
                if a.name == wanted {
                    action = a;
                }
            }
            await sign_in_with(action, {"username": username.strip(), "password": password});
            onDone();
        } except RemoteError as err {
            error = str(err.detail);
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="auth card">
            <div className="brand big"><span className="logo">🥕</span> Larder</div>
            <p
                className="muted"
            >Your recipes, what they cost, what's in them, and the week's shopping.</p>
            <div className="tabs" role="tablist">
                <button
                    role="tab"
                    className={"tab" + (" on" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    role="tab"
                    className={"tab" + (" on" if mode == "signup" else "")}
                    onClick={lambda {
                        mode = "signup";
                        error = "";
                    }}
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
                        autoComplete={"new-password" if mode == "signup" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<p
                    className="hint"
                >At least 8 characters. Usernames are 3–32 letters, digits, '.', '_' or '-'.</p>
                    if mode == "signup"
                    else None}
                {<div className="alert" role="alert">{error}</div> if error != "" else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {("Working…" if busy else ("Create account" if mode == "signup" else "Log in"))}
                </button>
            </form>
        </div>
    </div>;
}
