impl AuthForm(onDone: any) -> JsxElement {
    has mode: str = "in";
    has email: str = "";
    has password: str = "";
    has name: str = "";
    has error: str = "";
    has busy: bool = False;
    has shown: str = "";

    async def submit(e: any) {
        e.preventDefault();
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            if mode == "up" {
                way: any = [a for a in asks.actions if a.name == "register"][0];
                await sign_in_with(
                    way,
                    {
                        "username": "u" + crypto.randomUUID().replace("-", "")[:24],
                        "email": email.strip(),
                        "password": password,
                    },
                );
                saved: Profile = await ensure_me(name.strip());
                shown = saved.name;
            } else {
                way: any = [a for a in asks.actions if a.name == "login"][0];
                await sign_in_with(way, {"username": email.strip(), "password": password});
                saved: Profile = await ensure_me("");
                shown = saved.name;
            }
            await onDone(shown);
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    return <section class="auth">
        <h1>Tripsplit</h1>
        <p class="lede">Shared trip expenses, settled to the cent.</p>
        <div class="tabs">
            <button
                class={"tab on" if mode == "in" else "tab"}
                onClick={lambda {
                    mode = "in";
                    error = "";
                }}
            >Sign in</button>
            <button
                class={"tab on" if mode == "up" else "tab"}
                onClick={lambda {
                    mode = "up";
                    error = "";
                }}
            >Create account</button>
        </div>
        <form onSubmit={submit} class="stack">
            {""
                if mode == "in"
                else <label>Your name<input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                        required
                    /></label>}
            <label>Email<input
                    type="email"
                    value={email}
                    onInput={lambda (e: any) { email = e.target.value; }}
                    required
                /></label>
            <label>Password<input
                    type="password"
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                    required
                /></label>
            <p class="error">{error}</p>
            <button type="submit" disabled={busy}>
                {"Create account" if mode == "up" else "Sign in"}
            </button>
        </form>
    </section>;
}
