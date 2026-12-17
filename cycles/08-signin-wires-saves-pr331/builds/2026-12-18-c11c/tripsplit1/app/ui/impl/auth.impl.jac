impl AuthForm(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has mode: str = "in";
    has email: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        address = email.strip().lower();
        if "@" not in address or address.startswith("@") or address.endswith("@") {
            error = "Enter your email address.";
            return;
        }
        if len(password) < 8 {
            error = "A password has at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            want = "register" if mode == "up" else "login";
            action = [a for a in asks.actions if a.name == want][0];
            given: dict[str, str] = {
                "username": address.replace("@", " at "),
                "password": password,
            };
            if mode == "up" {
                given["email"] = address;
            }
            await sign_in_with(action, given);
            password = "";
            busy = False;
            await onDone();
        } except RemoteError as err {
            busy = False;
            error = err.detail;
        }
    }

    return <section class="card auth">
        <h1>{"Create your account" if mode == "up" else "Sign in"}</h1>
        <p class="muted">Split trip costs with friends, to the cent.</p>
        <form onSubmit={submit} class="stack">
            <label class="field">
                <span>Email</span>
                <input
                    type="email"
                    autocomplete="email"
                    required
                    value={email}
                    onInput={lambda (e: any) { email = e.target.value; }}
                />
            </label>
            <label class="field">
                <span>Password</span>
                <input
                    type="password"
                    autocomplete={"new-password" if mode == "up" else "current-password"}
                    required
                    minlength="8"
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                />
            </label>
            <p class="error" role="alert">{error}</p>
            <button type="submit" class="primary" disabled={busy}>
                {"Create account" if mode == "up" else "Sign in"}
            </button>
        </form>
        <p class="switch">
            {"Already have an account? " if mode == "up" else "New to Tripsplit? "}
            <button
                type="button"
                class="link"
                onClick={lambda {
                    mode = "in" if mode == "up" else "up";
                    error = "";
                }}
            >{"Sign in" if mode == "up" else "Create an account"}</button>
        </p>
    </section>;
}
