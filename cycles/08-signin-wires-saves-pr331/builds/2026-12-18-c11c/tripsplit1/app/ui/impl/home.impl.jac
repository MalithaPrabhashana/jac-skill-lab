impl StandingPill(cents: int) -> JsxElement {
    return <span class={"pill owe" if cents < 0 else ("pill get" if cents > 0 else "pill")}>
        {f"you owe {money_text(-cents)}"
            if cents < 0
            else (f"you're owed {money_text(cents)}" if cents > 0 else "settled")}
    </span>;
}

impl Home(who: Me, onSignOut: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has trips: list[TripCard] = [];
    has loaded: bool = False;
    has name: str = "";
    has currency: str = "EUR";
    has code: str = "";
    has createError: str = "";
    has joinError: str = "";
    has busy: bool = False;
    has reminders: list[ReminderView] = [];

    async can with entry {
        trips = await my_trips();
        loaded = True;
        reminders = await my_reminders();
    }

    async def done(r: ReminderView) {
        try {
            reminders = await dismiss_reminder(r.id);
        } except RemoteError as err {
            createError = err.detail;
        }
    }

    async def create(e: any) {
        e.preventDefault();
        createError = "";
        busy = True;
        try {
            id = await create_trip(name, currency);
            busy = False;
            navigate(f"/trip/{id}");
        } except RemoteError as err {
            busy = False;
            createError = err.detail;
        }
    }

    async def join(e: any) {
        e.preventDefault();
        joinError = "";
        busy = True;
        try {
            id = await join_trip(code);
            busy = False;
            navigate(f"/trip/{id}");
        } except RemoteError as err {
            busy = False;
            joinError = err.detail;
        }
    }

    return <div class="stack">
        <div class="who">
            <span>Signed in as <b>{who.email}</b></span>
            <button class="link" onClick={onSignOut}>Sign out</button>
        </div>
        {None
            if len(reminders) == 0
            else <section class="stack" aria-label="Reminders">
                {[
                    <div class="reminder" role="status">
                        <Link to={f"/trip/{r.trip}"} class="remtext">{r.text}</Link>
                        <button
                            class="link"
                            aria-label={f"Dismiss: {r.text}"}
                            onClick={lambda { done(r) }}
                        >Dismiss</button>
                    </div>
                    for r in reminders
                ]}
            </section>}
        <section class="card stack">
            <h1>Your trips</h1>
            {<p class="muted">Loading…</p>
                if not loaded
                else (
                    <p
                        class="empty"
                    >No trips yet. Start one below, or join a friend's with their invite code.</p>
                        if len(trips) == 0
                        else <ul class="list">
                            {[
                                <li>
                                    <Link to={f"/trip/{t.id}"} class="trip">
                                        <span class="stack" style="gap:2px">
                                            <span class="tname">{t.name}</span>
                                            <span
                                                class="muted small"
                                            >{t.currency} · {t.members} {"member"
                                                    if t.members == 1
                                                    else "members"}</span>
                                        </span>
                                        <StandingPill cents={t.mine} />
                                    </Link>
                                </li>
                                for t in trips
                            ]}
                        </ul>
                )}
        </section>
        <div class="grid two">
            <section class="card">
                <form class="stack" onSubmit={create}>
                    <h2>Start a trip</h2>
                    <label class="field">
                        <span>Name</span>
                        <input
                            type="text"
                            required
                            maxlength="80"
                            placeholder="Lisbon 2027"
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <label class="field">
                        <span>Currency</span>
                        <select
                            value={currency}
                            onChange={lambda (e: any) { currency = e.target.value; }}
                        >{[<option value={c}>{c}</option> for c in CURRENCIES]}</select>
                    </label>
                    <p class="error" role="alert">{createError}</p>
                    <button type="submit" class="primary" disabled={busy}>Create trip</button>
                </form>
            </section>
            <section class="card">
                <form class="stack" onSubmit={join}>
                    <h2>Join a trip</h2>
                    <label class="field">
                        <span>Invite code</span>
                        <input
                            type="text"
                            required
                            autocomplete="off"
                            autocapitalize="characters"
                            spellcheck="false"
                            placeholder="K7Q2MX"
                            value={code}
                            onInput={lambda (e: any) { code = e.target.value; }}
                        />
                    </label>
                    <p class="error" role="alert">{joinError}</p>
                    <button type="submit" disabled={busy}>Join trip</button>
                </form>
            </section>
        </div>
    </div>;
}
