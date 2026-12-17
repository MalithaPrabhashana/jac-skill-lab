impl page -> JsxPage {
    has mode: str = "in";
    has email: str = "";
    has password: str = "";
    has said: str = "";
    has busy: bool = False;

    async def go(e: any) {
        e.preventDefault();
        said = "";
        address = email.strip();
        if "@" not in address {
            said = "Enter your email address.";
            return;
        }
        if len(password) < 8 {
            said = "A password has at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            wanted = "register" if mode == "up" else "login";
            action = [a for a in asks.actions if a.name == wanted][0];
            if mode == "up" {
                account = await account_for(address);
                await sign_in_with(
                    action, {"username": account, "email": address, "password": password}
                );
            } else {
                await sign_in_with(action, {"username": address, "password": password});
            }
            window.location.assign("/");
        } except RemoteError as err {
            said = "Wrong email or password."
                if mode == "in" and "incorrect" in str(err.detail)
                else str(err.detail);
            busy = False;
        }
    }

    return <main class="narrow">
        <h1 class="brand-big">Tripsplit</h1>
        <p class="muted">Log what everyone paid on a trip. See who owes whom.</p>
        <div class="tabs" role="tablist">
            <button
                type="button"
                role="tab"
                aria-selected={"true" if mode == "in" else "false"}
                class={"tab on" if mode == "in" else "tab"}
                onClick={lambda {
                    mode = "in";
                    said = "";
                }}
            >Sign in</button>
            <button
                type="button"
                role="tab"
                aria-selected={"true" if mode == "up" else "false"}
                class={"tab on" if mode == "up" else "tab"}
                onClick={lambda {
                    mode = "up";
                    said = "";
                }}
            >Create account</button>
        </div>
        <form class="card stack" onSubmit={go}>
            <label class="field">
                <span>Email</span>
                <input
                    type="email"
                    name="email"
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
                    name="password"
                    autocomplete={"new-password" if mode == "up" else "current-password"}
                    required
                    minlength="8"
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                />
            </label>
            <p class="error" role="alert">{said}</p>
            <button class="primary" type="submit" disabled={busy}>
                {"Create account" if mode == "up" else "Sign in"}
            </button>
        </form>
    </main>;
}
