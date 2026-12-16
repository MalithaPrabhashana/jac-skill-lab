impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has problem: str = "";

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
                problem = "Signing up is not open on this server.";
            } else {
                await sign_in_with(
                    picked[0], {"username": username.strip().lower(), "password": password}
                );
                navigate("/recipes");
            }
        } except RemoteError as err {
            problem = str(err.detail);
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <h1>Welcome to Larder</h1>
            <p
                className="muted"
            >Keep your recipes, know what they cost and what's in them, and plan the week.</p>
            <div className="tabs" role="tablist">
                <button
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        problem = "";
                    }}
                >Log in</button>
                <button
                    role="tab"
                    aria-selected={mode == "register"}
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        problem = "";
                    }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />{<span className="hint">3 to 32 letters, digits, '.', '_' or '-'.</span>
                        if mode == "register"
                        else None}</label>
                <label className="field">Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />{<span className="hint">At least 8 characters.</span>
                        if mode == "register"
                        else None}</label>
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <button type="submit" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating account…")
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </div>;
}
