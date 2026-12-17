impl page -> JsxPage {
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
        if email.strip() == "" or password == "" {
            problem = "Enter your email and password.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks = await sign_in_asks();
            way = [a for a in asks.actions if a.name == "login"][0];
            await sign_in_with(way, {"username": email.strip().lower(), "password": password});
            navigate("/");
        } except RemoteError as err {
            problem = said(err.detail);
        }
        busy = False;
    }

    return <main class="auth">
        <h1 class="brand">Tripsplit</h1>
        <form class="card" onSubmit={submit}>
            <h2>Sign in</h2>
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
                autocomplete="current-password"
                value={password}
                onInput={lambda (e: any) { password = e.target.value; }}
            />
            <p class="error" role="alert">{problem}</p>
            <button type="submit" disabled={busy}>Sign in</button>
            <p class="aside">New here? <Link to="/signup">Create an account</Link></p>
        </form>
    </main>;
}
