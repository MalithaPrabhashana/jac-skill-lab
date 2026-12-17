impl page -> JsxPage {
    has signed: bool = False;
    has ready: bool = False;
    has mode: str = "login";
    has email: str = "";
    has password: str = "";
    has auth_error: str = "";
    has busy: bool = False;
    has trips: list[TripRow] = [];
    has notices: list[NoticeRow] = [];
    has trip_name: str = "";
    has currency: str = "EUR";
    has code: str = "";
    has error: str = "";

    async def reload {
        trips = await my_trips();
        notices = await my_reminders();
    }

    async can with entry {
        signed = await signed_in();
        if signed {
            await reload();
        }
        ready = True;
    }

    async def submit(e: any) {
        e.preventDefault();
        auth_error = "";
        busy = True;
        try {
            asks: any = await sign_in_asks();
            action = [a for a in asks.actions if a.name == mode][0];
            if mode == "register" {
                name = username_for(email);
                if name == "" {
                    auth_error = "Use an email address, such as ana@example.com.";
                } else {
                    await sign_in_with(
                        action, {"username": name, "email": email.strip(), "password": password}
                    );
                }
            } else {
                await sign_in_with(action, {"username": email.strip(), "password": password});
            }
            signed = await signed_in();
            if signed {
                password = "";
                await reload();
            }
        } except RemoteError as err {
            auth_error = err.detail;
        }
        busy = False;
    }

    async def create(e: any) {
        e.preventDefault();
        error = "";
        try {
            made = await create_trip(trip_name, currency);
            navigate("/trip/" + made.id);
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def join(e: any) {
        e.preventDefault();
        error = "";
        try {
            joined = await join_trip(code);
            navigate("/trip/" + joined.id);
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def dismiss(notice_id: str) {
        error = "";
        try {
            await dismiss_reminder(notice_id);
            await reload();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    def trip_item(t: any) -> JsxElement {
        return <div class="between" key={t.id}>
            <Link to={"/trip/" + t.id}>{t.name}</Link>
            <span class="muted num">{t.currency} · {t.members} {"member"
                    if t.members == 1
                    else "members"}</span>
        </div>;
    }

    def notice_item(n: any) -> JsxElement {
        return <div class="between" key={n.id}>
            <span>{n.text}</span>
            <button type="button" onClick={lambda { dismiss(n.id) }}>Dismiss</button>
        </div>;
    }

    return <section>
        {<div>
            {<div class="card">
                <h2>Reminders</h2>
                {[notice_item(n) for n in notices]}
                {<p class="muted">Nothing to remind you of.</p>
                    if len(notices) == 0
                    else <span></span>}
            </div>
                if len(notices) > 0
                else <span></span>}
            <div class="card">
                <h2>Your trips</h2>
                {[trip_item(t) for t in trips]}
                {<p
                    class="muted"
                >You are not on a trip yet. Make one, or join with an invite code.</p>
                    if len(trips) == 0
                    else <span></span>}
            </div>
            {<p class="bad">{error}</p> if error != "" else <span></span>}
            <div class="card">
                <h2>New trip</h2>
                <form onSubmit={create}>
                    <label for="trip-name">Name</label>
                    <input
                        id="trip-name"
                        value={trip_name}
                        onInput={lambda (e: any) { trip_name = e.target.value; }}
                    />
                    <label for="trip-currency">Currency</label>
                    <input
                        id="trip-currency"
                        value={currency}
                        onInput={lambda (e: any) { currency = e.target.value; }}
                    />
                    <div class="row mt">
                        <button class="primary" type="submit">Create trip</button>
                    </div>
                </form>
            </div>
            <div class="card">
                <h2>Join a trip</h2>
                <form onSubmit={join}>
                    <label for="invite">Invite code</label>
                    <input
                        id="invite"
                        value={code}
                        onInput={lambda (e: any) { code = e.target.value; }}
                    />
                    <div class="row mt"><button class="primary" type="submit">Join</button></div>
                </form>
            </div>
        </div>
            if signed
            else <form class="card" onSubmit={submit}>
                <h2>{"Create an account" if mode == "register" else "Sign in"}</h2>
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
                    autocomplete={"new-password" if mode == "register" else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                />
                {<p class="bad">{auth_error}</p> if auth_error != "" else <span></span>}
                <div class="row mt">
                    <button class="primary" type="submit" disabled={busy}>
                        {"Create account" if mode == "register" else "Sign in"}
                    </button>
                    <button
                        type="button"
                        onClick={lambda {
                            mode = "login" if mode == "register" else "register";
                            auth_error = "";
                        }}
                    >{"I have an account" if mode == "register" else "Create an account"}</button>
                </div>
            </form>}
    </section>;
}
