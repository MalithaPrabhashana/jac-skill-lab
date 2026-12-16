impl money(x: float) -> str {
    return f"${x:.2f}";
}

impl qty_text(x: float) -> str {
    text = f"{x:.3f}";
    while text.endswith("0") {
        text = text[:-1];
    }
    if text.endswith(".") {
        text = text[:-1];
    }
    return text;
}

impl unit_money(x: float) -> str {
    text = f"{x:.4f}";
    while text.endswith("0") and len(text) - text.index(".") > 3 {
        text = text[:-1];
    }
    return "$" + text;
}

impl Spinner(label: str = "Loading") -> JsxElement {
    return <p class="spinner" role="status"><span
            class="dot"
            aria-hidden="true"
        ></span>{label}…</p>;
}

impl ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement {
    return <div class="error-note" role="alert">
        <span>{message}</span>
        {<button class="btn small" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl LoginForm(onDone: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        problem = "";
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [
                a
                for a in asks.actions
                if a.name == ("register" if mode == "signup" else "login")
            ];
            if len(picked) == 0 {
                problem = "Signing in is not available right now.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                who = await signed_in_as();
                password = "";
                onDone(who);
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <section class="auth card">
        <h1>{"Create your larder" if mode == "signup" else "Welcome back"}</h1>
        <p
            class="muted"
        >Keep your recipes, know what they cost and what's in them, and plan your week.</p>
        <div class="tabs" role="tablist">
            <button
                type="button"
                role="tab"
                class={"tab active" if mode == "login" else "tab"}
                onClick={lambda {
                    mode = "login";
                    problem = "";
                }}
            >Log in</button>
            <button
                type="button"
                role="tab"
                class={"tab active" if mode == "signup" else "tab"}
                onClick={lambda {
                    mode = "signup";
                    problem = "";
                }}
            >Sign up</button>
        </div>
        <form onSubmit={submit} class="stack">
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
                    autocomplete={"new-password" if mode == "signup" else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                />
            </label>
            {<p class="hint">At least 8 characters. Usernames use a-z, 0-9, . _ -</p>
                if mode == "signup"
                else None}
            {<ErrorNote message={problem} /> if problem != "" else None}
            <button class="btn primary" type="submit" disabled={busy}>
                {("Working…" if busy else ("Sign up" if mode == "signup" else "Log in"))}
            </button>
        </form>
    </section>;
}
