impl page -> JsxPage {
    has mode: str = "in";
    has email: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async can with entry {
        if await signed_in() {
            window.location.replace("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        address = email.strip().lower();
        if address.count("@") != 1 or address.startswith("@") or address.endswith("@") {
            problem = "Enter your email address.";
            return;
        }
        if len(password) < 8 {
            problem = "A password has at least 8 characters.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks = await sign_in_asks();
            want = "register" if mode == "up" else "login";
            action = [a for a in asks.actions if a.name == want][0];
            given = {"username": address.replace("@", "~"), "password": password};
            if mode == "up" {
                given = {
                    "username": address.replace("@", "~"),
                    "email": address,
                    "password": password,
                };
            }
            await sign_in_with(action, given);
            window.location.assign("/");
        } except RemoteError as err {
            problem = err.detail.replace("username or email", "email").replace(
                "username or password", "email or password"
            );
            busy = False;
        }
    }

    return <section class="auth">
        <h1>{"Create your account" if mode == "up" else "Sign in"}</h1>
        <p class="muted">Split trip costs with friends, to the cent.</p>
        <form class="card stack" onSubmit={submit}>
            <label class="field">
                <span>Email</span>
                <input
                    type="email"
                    autocomplete="email"
                    value={email}
                    onInput={lambda (e: any) { email = e.target.value; }}
                />
            </label>
            <label class="field">
                <span>Password</span>
                <input
                    type="password"
                    autocomplete={"new-password" if mode == "up" else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                />
            </label>
            <p class="error" role="alert">{problem}</p>
            <button type="submit" disabled={busy}>
                {"Create account" if mode == "up" else "Sign in"}
            </button>
        </form>
        <p class="switch">
            {"Already have an account?" if mode == "up" else "New to Tripsplit?"}
            <button
                class="link"
                type="button"
                onClick={lambda {
                    mode = "in" if mode == "up" else "up";
                    problem = "";
                }}
            >{"Sign in" if mode == "up" else "Create an account"}</button>
        </p>
    </section>;
}
