impl AuthScreen(onDone: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "signup" and len(password) < 8 {
            error = "Choose a password of at least 8 characters.";
            return;
        }
        busy = True;
        wanted = "register" if mode == "signup" else "login";
        try {
            asks: any = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == wanted];
            if len(picked) == 0 {
                error = "Signing in is not available right now.";
            } else {
                await sign_in_with(
                    picked[0], {"username": username.strip(), "email": "", "password": password}
                );
                who = await signed_in_as();
                busy = False;
                onDone(who);
                return;
            }
        } except RemoteError as problem {
            error = problem.detail;
        }
        busy = False;
    }

    def switch_to(next: str) {
        mode = next;
        error = "";
    }

    title = "Welcome back" if mode == "login" else "Make your larder";
    action = "Log in" if mode == "login" else "Create account";

    return <main className="auth">
        <section className="auth-card">
            <div className="brand brand-large"><span
                    className="brand-mark"
                    aria-hidden="true"
                >L</span>Larder</div>
            <p
                className="auth-lede"
            >Recipes inside recipes, costed to the cent, with every allergen traced.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"tab" + (" active" if mode == "login" else "")}
                    onClick={lambda { switch_to("login"); }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "signup"}
                    className={"tab" + (" active" if mode == "signup" else "")}
                    onClick={lambda { switch_to("signup"); }}
                >Sign up</button>
            </div>
            <h1 className="auth-title">{title}</h1>
            <form className="stack" onSubmit={submit}>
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
                    {<small className="hint">At least 8 characters.</small>
                        if mode == "signup"
                        else None}
                </label>
                {<p className="form-error" role="alert">{error}</p> if error != "" else None}
                <button type="submit" className="btn btn-primary btn-block" disabled={busy}>
                    {"Please wait…" if busy else action}
                </button>
            </form>
        </section>
    </main>;
}
