impl page -> JsxPage {
    has home: Home | None = None,
        name: str = "",
        currency: str = "EUR",
        code: str = "",
        made_said: str = "",
        join_said: str = "",
        busy: bool = False;

    async def load {
        home = await my_home();
    }

    async can with entry {
        if not await signed_in() {
            navigate("/signin");
        } else {
            await load();
        }
    }

    async def forget(reminder_id: str) {
        try {
            await dismiss_reminder(reminder_id);
        } except RemoteError {}
        await load();
    }

    async def leave_app {
        await sign_out();
        navigate("/signin");
    }

    async def make(e: any) {
        e.preventDefault();
        if name.strip() == "" {
            made_said = "Give the trip a name.";
            return;
        }
        busy = True;
        try {
            tid = await create_trip(name, currency);
            busy = False;
            navigate("/trip/" + tid);
        } except RemoteError as err {
            busy = False;
            made_said = err.detail;
        }
    }

    async def join(e: any) {
        e.preventDefault();
        if code.strip() == "" {
            join_said = "Enter the invite code a member gave you.";
            return;
        }
        busy = True;
        try {
            tid = await join_trip(code);
            busy = False;
            navigate("/trip/" + tid);
        } except RemoteError as err {
            busy = False;
            join_said = err.detail;
        }
    }

    return <section class="stack">
        <div class="who">
            <span>{home.email if home is not None else ""}</span>
            <button type="button" class="link" onClick={leave_app}>Sign out</button>
        </div>
        {(
            None
                if home is None or len(home.reminders) == 0
                else <ul class="list stack" aria-label="Reminders">
                    {[
                        <li class="reminder" role="status">
                            <Link to={"/trip/" + r.trip}>{r.text}</Link>
                            <button
                                type="button"
                                class="small"
                                aria-label={"Dismiss: " + r.text}
                                onClick={lambda { forget(r.id) }}
                            >Dismiss</button>
                        </li>
                        for r in home.reminders
                    ]}
                </ul>
        )}
        <h1>Your trips</h1>
        <div class="card">
            {(
                <p class="muted">Loading…</p>
                    if home is None
                    else <p
                        class="muted"
                    >No trips yet. Start one below, or join one with its invite code.</p>
                        if len(home.trips) == 0
                        else <ul class="list">
                            {[
                                <li>
                                    <Link to={"/trip/" + t.id} class="trip-link">
                                        <span>
                                            <strong>{t.name}</strong>
                                            <br />
                                            <span class="muted small">
                                                {f"{t.members} "
                                                    f"member{'' if t.members == 1 else 's'} · "
                                                    f"{t.currency}"}
                                            </span>
                                        </span>
                                        <span
                                            class={"amount " + ("owe" if t.balance < 0 else "get" if t.balance > 0 else "muted")}
                                        >
                                            {(
                                                "settled"
                                                    if t.balance == 0
                                                    else f"you owe {fmt_cents(-t.balance)}"
                                                        if t.balance < 0
                                                        else f"you get {fmt_cents(t.balance)}"
                                            )}
                                        </span>
                                    </Link>
                                </li>
                                for t in home.trips
                            ]}
                        </ul>
            )}
        </div>
        <div class="grid">
            <form class="card stack" onSubmit={make}>
                <h2>Start a trip</h2>
                <label for="trip-name">Name</label>
                <input
                    id="trip-name"
                    maxlength="80"
                    placeholder="Lisbon 2027"
                    value={name}
                    onInput={lambda (e: any) { name = e.target.value; }}
                />
                <label for="trip-currency">Currency</label>
                <select
                    id="trip-currency"
                    value={currency}
                    onChange={lambda (e: any) { currency = e.target.value; }}
                >{[<option value={c}>{c}</option> for c in currencies]}</select>
                <p class="error" role="alert">{made_said}</p>
                <button type="submit" class="primary" disabled={busy}>Start trip</button>
            </form>
            <form class="card stack" onSubmit={join}>
                <h2>Join a trip</h2>
                <label for="invite">Invite code</label>
                <input
                    id="invite"
                    autocomplete="off"
                    autocapitalize="characters"
                    placeholder="ABCD2345"
                    value={code}
                    onInput={lambda (e: any) { code = e.target.value; }}
                />
                <p class="error" role="alert">{join_said}</p>
                <button type="submit" disabled={busy}>Join trip</button>
            </form>
        </div>
    </section>;
}
