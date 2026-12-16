impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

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
            chosen: list[any] = [a for a in asks.actions if a.name == mode];
            if len(chosen) == 0 {
                error = "This server does not offer that way of signing in.";
            } else {
                await sign_in_with(chosen[0], {"username": username.strip(), "password": password});
                window.location.assign("/");
            }
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    def switch_mode {
        mode = "register" if mode == "login" else "login";
        error = "";
    }

    return <section class="auth">
        <div class="card auth-card">
            <h1>{"Welcome back" if mode == "login" else "Make your larder"}</h1>
            <p class="muted">
                {"Log in to see your recipes, larder and week plan."
                    if mode == "login"
                    else "Create an account. Your recipes are yours alone."}
            </p>
            <form class="stack" onSubmit={submit}>
                <label class="field">
                    <span>Username</span>
                    <input
                        name="username"
                        autocomplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Password</span>
                    <input
                        name="password"
                        type="password"
                        autocomplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<span class="hint">At least 8 characters.</span>
                        if mode == "register"
                        else None}
                </label>
                {<Notice message={error} tone="bad" /> if error != "" else None}
                <button type="submit" class="btn primary wide" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating account…")
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
            <p class="switch">
                {"New to Larder?" if mode == "login" else "Already have an account?"}
                <button type="button" class="link" onClick={switch_mode}>
                    {"Create an account" if mode == "login" else "Log in"}
                </button>
            </p>
        </div>
    </section>;
}
