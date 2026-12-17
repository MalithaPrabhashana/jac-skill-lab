impl page -> JsxPage {
    has data: HomeView | None = None;
    has loading: bool = True;
    has kinds: list[str] = ["EUR"];
    has name: str = "";
    has currency: str = "EUR";
    has code: str = "";
    has made_said: str = "";
    has join_said: str = "";
    has busy: bool = False;

    async def load {
        try {
            data = await home();
        } except RemoteError as err {
            made_said = str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
        kinds = await currencies();
    }

    async def make(e: any) {
        e.preventDefault();
        made_said = "";
        busy = True;
        try {
            made = await create_trip(name, currency);
            navigate("/trip/" + made);
        } except RemoteError as err {
            made_said = str(err.detail);
        }
        busy = False;
    }

    async def enter(e: any) {
        e.preventDefault();
        join_said = "";
        busy = True;
        try {
            joined = await join_trip(code);
            navigate("/trip/" + joined);
        } except RemoteError as err {
            join_said = str(err.detail);
        }
        busy = False;
    }

    async def dismiss_one(reminder_id: str) {
        try {
            await dismiss_reminder(reminder_id);
            await load();
        } except RemoteError as err {
            made_said = str(err.detail);
        }
    }

    trips = data.trips if data is not None else [];
    notes = data.reminders if data is not None else [];

    return <main>
        {<section class="stack" aria-label="Reminders">
            {[
                <div class="reminder" role="status">
                    <Link to={"/trip/" + r.trip_id} class="grow">{r.text}</Link>
                    <button
                        type="button"
                        class="ghost small"
                        onClick={lambda { dismiss_one(r.id) }}
                    >Dismiss</button>
                </div>
                for r in notes
            ]}
        </section>
            if len(notes) > 0
            else None}
        <section class="card stack" aria-labelledby="trips-h">
            <h1 id="trips-h">Your trips</h1>
            {<p class="muted">Loading…</p> if loading else None}
            {<p
                class="empty"
            >No trips yet. Start one below, or join a friend's with their invite code.</p>
                if not loading and len(trips) == 0
                else None}
            <ul class="list">
                {[
                    <li>
                        <Link to={"/trip/" + c.id} class="trip-link">
                            <span class="grow">
                                <span class="name">{c.name}</span>
                                <br />
                                <span class="muted small">{c.members} {"member"
                                        if c.members == 1
                                        else "members"} · {c.currency}</span>
                            </span>
                            <span
                                class={"amount " + ("owe" if c.balance_cents < 0 else ("get" if c.balance_cents > 0 else "muted"))}
                            >
                                {("you owe " + c.balance[1:])
                                    if c.balance_cents < 0
                                    else (
                                        ("you get " + c.balance)
                                            if c.balance_cents > 0
                                            else "settled"
                                    )}
                            </span>
                        </Link>
                    </li>
                    for c in trips
                ]}
            </ul>
        </section>
        <div class="grid2">
            <form class="card stack" onSubmit={make} aria-labelledby="new-h">
                <h2 id="new-h">Start a trip</h2>
                <label class="field">
                    <span>Name</span>
                    <input
                        type="text"
                        name="trip-name"
                        placeholder="Lisbon 2027"
                        maxlength="80"
                        required
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Currency</span>
                    <select
                        name="currency"
                        value={currency}
                        onChange={lambda (e: any) { currency = e.target.value; }}
                    >{[<option value={k}>{k}</option> for k in kinds]}</select>
                </label>
                <p class="error" role="alert">{made_said}</p>
                <button class="primary" type="submit" disabled={busy}>Create trip</button>
            </form>
            <form class="card stack" onSubmit={enter} aria-labelledby="join-h">
                <h2 id="join-h">Join a trip</h2>
                <label class="field">
                    <span>Invite code</span>
                    <input
                        type="text"
                        name="code"
                        placeholder="ABC234"
                        autocomplete="off"
                        autocapitalize="characters"
                        spellcheck="false"
                        required
                        value={code}
                        onInput={lambda (e: any) { code = e.target.value; }}
                    />
                </label>
                <p class="error" role="alert">{join_said}</p>
                <button type="submit" disabled={busy}>Join trip</button>
            </form>
        </div>
    </main>;
}
