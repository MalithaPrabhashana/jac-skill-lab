impl page -> JsxPage {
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
        if mode == "register" and len(password) < 8 {
            error = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks = await sign_in_asks();
            action = [a for a in asks.actions if a.name == mode][0];
            await sign_in_with(
                action, {"username": username.strip().lower(), "password": password}
            );
            navigate("/");
        } except RemoteError as err {
            error = err.detail or "That didn't work. Try again.";
        }
        busy = False;
    }

    return <section className="auth">
        <div className="card">
            <h1>{"Welcome back" if mode == "login" else "Create your larder"}</h1>
            <p
                className="muted"
            >Recipes, costs, allergens and a weekly shopping list, all in one place.</p>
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
                >
                    Log in
                </button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "register"}
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >
                    Sign up
                </button>
            </div>
            <form onSubmit={submit}>
                <label className="field">
                    Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                <label className="field">
                    Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<p className="notice error" role="alert">{error}</p> if error != "" else None}
                <button type="submit" className="primary" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating…")
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </section>;
}
