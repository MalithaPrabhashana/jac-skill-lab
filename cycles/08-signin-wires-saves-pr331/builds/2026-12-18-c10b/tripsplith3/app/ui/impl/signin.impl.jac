impl handle_for(email: str) -> str {
    letters = "".join([
        c
        for c in email.split("@")[0].lower()
        if c in "abcdefghijklmnopqrstuvwxyz0123456789"
    ]);
    suffix = str(int(Math.random() * 2176782336)).rjust(6, "0");
    return (letters[:20] if letters else "user") + "-" + suffix;
}

impl SignIn(done: any) -> JsxElement {
    has mode: str = "in";
    has email: str = "";
    has password: str = "";
    has said: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        busy = True;
        said = "";
        try {
            asks = await sign_in_asks();
            if mode == "up" {
                action = [a for a in asks.actions if a.name == "register"][0];
                await sign_in_with(
                    action, {"username": handle_for(email), "email": email, "password": password}
                );
            } else {
                action = [a for a in asks.actions if a.name == "login"][0];
                await sign_in_with(action, {"username": email, "password": password});
            }
            await set_email(email);
        } except RemoteError as err {
            said = err.detail;
            busy = False;
            return;
        }
        email = "";
        password = "";
        busy = False;
        await done();
    }

    return <form class="card" onSubmit={submit}>
        <h2>{"Create an account" if mode == "up" else "Sign in"}</h2>
        <label for="email">Email</label>
        <input
            id="email"
            type="email"
            autocomplete="email"
            value={email}
            onInput={lambda (e: any) { email = e.target.value; }}
        />
        <label for="password">Password</label>
        <input
            id="password"
            type="password"
            value={password}
            autocomplete={"new-password" if mode == "up" else "current-password"}
            onInput={lambda (e: any) { password = e.target.value; }}
        />
        <p class="error">{said}</p>
        <div class="row">
            <button class="primary" type="submit" disabled={busy}>
                {"Create account" if mode == "up" else "Sign in"}
            </button>
            <button
                type="button"
                onClick={lambda {
                    mode = "in" if mode == "up" else "up";
                    said = "";
                }}
            >{"I have an account" if mode == "up" else "Create an account"}</button>
        </div>
    </form>;
}
