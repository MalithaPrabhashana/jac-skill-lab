impl page -> JsxPage {
    has trips: list[TripSummary] = [];
    has loaded: bool = False;
    has name: str = "";
    has currency: str = "EUR";
    has code: str = "";
    has problem: str = "";
    has join_problem: str = "";
    has busy: bool = False;
    has reminders: list[ReminderView] = [];

    async def load {
        try {
            trips = await my_trips();
            reminders = await my_reminders();
        } except RemoteError as err {
            problem = err.detail;
        }
        loaded = True;
    }

    async can with entry {
        if not await signed_in() {
            navigate("/signin");
        } else {
            await load();
        }
    }

    async def done_with(reminder_id: str) {
        try {
            reminders = await dismiss(reminder_id);
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    async def create(e: any) {
        e.preventDefault();
        problem = "";
        busy = True;
        try {
            made: TripSummary = await new_trip(name, currency);
            name = "";
            navigate(f"/trip/{made.id}");
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    async def join(e: any) {
        e.preventDefault();
        join_problem = "";
        busy = True;
        try {
            joined: TripSummary = await join_by_code(code);
            code = "";
            navigate(f"/trip/{joined.id}");
        } except RemoteError as err {
            join_problem = err.detail;
        }
        busy = False;
    }

    return <div class="stack">
        <section class="section">
            <ul class="list reminders" aria-label="Reminders">
                {[
                    <li class="reminder">
                        <span>
                            <Link to={f"/trip/{r.trip_id}"}>{r.text}</Link>
                            <span class="muted small-text"> {r.currency}</span>
                        </span>
                        <button
                            class="ghost small"
                            onClick={lambda { done_with(r.id) }}
                        >Dismiss</button>
                    </li>
                    for r in reminders
                ]}
            </ul>
            <h1>Your trips</h1>
            <p class="muted">
                {"Loading…"
                    if not loaded
                    else (
                        "Start a trip, or join one with its invite code."
                            if len(trips) == 0
                            else "Trips you are a member of."
                    )}
            </p>
            <ul class="list">
                {[
                    <li>
                        <Link class="card trip-link" to={f"/trip/{t.id}"}>
                            <span>
                                <span class="trip-name">{t.name}</span>
                                <br />
                                <span class="muted small-text">{t.member_count} {"member"
                                        if t.member_count == 1
                                        else "members"} · {t.currency}</span>
                            </span>
                            <span
                                class={"amount " + ("owe" if t.my_balance_cents < 0 else ("owed" if t.my_balance_cents > 0 else "muted"))}
                            >
                                {("you owe " + t.my_balance.lstrip("-"))
                                    if t.my_balance_cents < 0
                                    else (
                                        ("you are owed " + t.my_balance)
                                            if t.my_balance_cents > 0
                                            else "settled"
                                    )}
                            </span>
                        </Link>
                    </li>
                    for t in trips
                ]}
            </ul>
        </section>
        <div class="grid two section">
            <form class="card stack" onSubmit={create}>
                <h2>Start a trip</h2>
                <div class="row">
                    <label class="field grow">
                        <span>Name</span>
                        <input
                            value={name}
                            maxlength="60"
                            placeholder="Lisbon 2027"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <label class="field">
                        <span>Currency</span>
                        <select
                            value={currency}
                            onChange={lambda (e: any) { currency = e.target.value; }}
                        >{[<option value={c}>{c}</option> for c in currencies]}</select>
                    </label>
                </div>
                <p class="error" role="alert">{problem}</p>
                <button type="submit" disabled={busy}>Create trip</button>
            </form>
            <form class="card stack" onSubmit={join}>
                <h2>Join a trip</h2>
                <label class="field">
                    <span>Invite code</span>
                    <input
                        value={code}
                        placeholder="ABC234"
                        autocapitalize="characters"
                        spellcheck="false"
                        onInput={lambda (e: any) { code = e.target.value; }}
                    />
                </label>
                <p class="error" role="alert">{join_problem}</p>
                <button type="submit" disabled={busy}>Join trip</button>
            </form>
        </div>
    </div>;
}
