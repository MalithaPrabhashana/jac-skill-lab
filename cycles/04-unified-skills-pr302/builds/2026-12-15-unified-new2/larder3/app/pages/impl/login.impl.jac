impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            error = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                error = "Signing in is not available right now.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                navigate("/");
            }
        } except RemoteError as err {
            error = str(err.detail);
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <h1 className="auth-title">
                {"Welcome back" if mode == "login" else "Create your larder"}
            </h1>
            <p className="muted">
                {"Log in to your recipes, larder and week plan."
                    if mode == "login"
                    else "Sign up to keep your recipes, work out costs and plan your week."}
            </p>
            <div className="tabs">
                <button
                    className={"tab active" if mode == "login" else "tab"}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    className={"tab active" if mode == "register" else "tab"}
                    onClick={lambda {
                        mode = "register";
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
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<p
                    className="hint"
                >At least 8 characters. Usernames are 3–32 lowercase letters, digits, '.', '_' or '-'.</p>
                    if mode == "register"
                    else None}
                {<div className="alert alert-error" role="alert">{error}</div>
                    if error != ""
                    else None}
                <button className="btn btn-primary" type="submit" disabled={busy}>
                    {"Please wait…" if busy else ("Log in" if mode == "login" else "Sign up")}
                </button>
            </form>
        </div>
    </div>;
}
