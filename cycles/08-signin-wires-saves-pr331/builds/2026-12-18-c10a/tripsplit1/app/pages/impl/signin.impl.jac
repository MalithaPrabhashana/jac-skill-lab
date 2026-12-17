impl page -> JsxPage {
    has email: str = "",
        password: str = "",
        making: bool = False,
        said: str = "",
        busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        address = email.strip().lower();
        if not valid_email(address) {
            said = "Enter an email address, such as ana@example.com.";
            return;
        }
        if len(password) < 8 {
            said = "A password has at least 8 characters.";
            return;
        }
        said = "";
        busy = True;
        try {
            asks = await sign_in_asks();
            way = "register" if making else "login";
            action = [a for a in asks.actions if a.name == way][0];
            given = {"username": username_for(address), "password": password};
            if making {
                given = {**given, "email": address};
            }
            await sign_in_with(action, given);
            busy = False;
            navigate("/");
        } except RemoteError as err {
            busy = False;
            said = "That email is already signed up: sign in instead."
                if "taken" in err.detail
                else "Wrong email or password." if "incorrect" in err.detail else err.detail;
        }
    }

    return <section class="card narrow">
        <h1>{"Create your account" if making else "Sign in"}</h1>
        <p class="muted">Split what a trip costs with the friends you travel with.</p>
        <form onSubmit={submit} class="stack">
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
                autocomplete={"new-password" if making else "current-password"}
                value={password}
                onInput={lambda (e: any) { password = e.target.value; }}
            />
            <p class="error" role="alert">{said}</p>
            <button type="submit" class="primary" disabled={busy}>
                {"Create account" if making else "Sign in"}
            </button>
        </form>
        <p class="switch">
            {"Already have an account?" if making else "New to Tripsplit?"}
            <button
                type="button"
                class="link"
                onClick={lambda {
                    making = not making;
                    said = "";
                }}
            >{"Sign in" if making else "Create an account"}</button>
        </p>
    </section>;
}
