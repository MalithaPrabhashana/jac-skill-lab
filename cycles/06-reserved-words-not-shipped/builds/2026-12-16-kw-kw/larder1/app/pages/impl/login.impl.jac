impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

    creating = mode == "register";

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if creating and len(password) < 8 {
            error = "Choose a password of at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                error = "Signing in isn't available right now.";
            } else {
                await sign_in_with(
                    picked[0], {"username": username.strip().lower(), "password": password}
                );
                window.location.assign("/");
            }
        } except RemoteError as err {
            said = err.detail or "Couldn't reach Larder. Check your connection and try again.";
            error = said[0].upper() + said[1:] + ("" if said.endswith(".") else ".");
        }
        busy = False;
    }

    def choose(to: str) {
        mode = to;
        error = "";
    }

    return <section className="auth">
        <div className="auth-card card">
            <h1>{"Create your larder" if creating else "Welcome back"}</h1>
            <p className="muted">
                {"Keep your recipes, costs and allergens in one place."
                    if creating
                    else "Log in to your recipes and plans."}
            </p>
            <div className="segmented" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={not creating}
                    className={"seg active" if not creating else "seg"}
                    onClick={lambda { choose("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={creating}
                    className={"seg active" if creating else "seg"}
                    onClick={lambda { choose("register"); }}
                >Sign up</button>
            </div>
            <form onSubmit={submit} className="stack">
                <label className="field">
                    <span>Username</span>
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onChange={lambda (e: any) { username = e.target.value; }}
                        placeholder="e.g. sam"
                    />
                </label>
                <label className="field">
                    <span>Password</span>
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if creating else "current-password"}
                        value={password}
                        onChange={lambda (e: any) { password = e.target.value; }}
                        placeholder={"At least 8 characters" if creating else ""}
                    />
                </label>
                {<div className="state problem" role="alert">
                    <span className="problem-text">{error}</span>
                </div>
                    if error != ""
                    else None}
                <button type="submit" className="btn primary wide" disabled={busy}>
                    {("Creating account…" if creating else "Logging in…")
                        if busy
                        else ("Create account" if creating else "Log in")}
                </button>
            </form>
            <p
                className="muted small"
            >Usernames are 3 to 32 letters, digits, dots, dashes or underscores.</p>
        </div>
    </section>;
}
