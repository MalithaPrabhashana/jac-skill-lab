impl handle_for(email: str) -> str {
    local = email.split("@")[0].lower();
    kept = "".join([c for c in local if c in "abcdefghijklmnopqrstuvwxyz0123456789"])[:20];
    tail = Math.random().toString(36).slice(2, 8);
    return (kept if kept != "" else "member") + "-" + tail;
}

impl page -> JsxPage {
    has name: str = "";
    has email: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async can with entry {
        if await signed_in() {
            navigate("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        address = email.strip().lower();
        if name.strip() == "" or address == "" {
            problem = "Enter your name and email.";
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
            way = [a for a in asks.actions if a.name == "register"][0];
            await sign_in_with(
                way, {"username": handle_for(address), "email": address, "password": password}
            );
            await save_profile(name.strip(), address);
            navigate("/");
        } except RemoteError as err {
            problem = said(err.detail);
        }
        busy = False;
    }

    return <main class="auth">
        <h1 class="brand">Tripsplit</h1>
        <form class="card" onSubmit={submit}>
            <h2>Create an account</h2>
            <label for="name">Your name</label>
            <input
                id="name"
                autocomplete="name"
                value={name}
                onInput={lambda (e: any) { name = e.target.value; }}
            />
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
                autocomplete="new-password"
                value={password}
                onInput={lambda (e: any) { password = e.target.value; }}
            />
            <p class="hint">At least 8 characters.</p>
            <p class="error" role="alert">{problem}</p>
            <button type="submit" disabled={busy}>Create account</button>
            <p class="aside">Have an account? <Link to="/signin">Sign in</Link></p>
        </form>
    </main>;
}
