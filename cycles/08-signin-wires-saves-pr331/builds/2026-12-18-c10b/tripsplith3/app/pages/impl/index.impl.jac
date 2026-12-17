impl page -> JsxPage {
    has trips: list[TripCard] = [];
    has notes: list[ReminderRow] = [];
    has title: str = "";
    has currency: str = "EUR";
    has invite: str = "";
    has said: str = "";

    async def load {
        trips = await my_trips();
        notes = await my_reminders();
    }

    async def gone(note: ReminderRow) {
        try {
            await dismiss_reminder(note.id);
            notes = [n for n in notes if n.id != note.id];
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def start(e: any) {
        e.preventDefault();
        try {
            made = await create_trip(title, currency);
            title = "";
            said = "";
            window.location.assign("/trip/" + made.id);
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def join(e: any) {
        e.preventDefault();
        try {
            joined = await join_trip(invite);
            invite = "";
            said = "";
            window.location.assign("/trip/" + joined.id);
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    return <section>
        {<div class="card notes">
            <h2>Reminders</h2>
            <ul class="list">
                {[
                    <li key={n.id}>
                        <div class="between"><span>{n.text}</span></div>
                        <div class="row">
                            <a href={"/trip/" + n.trip_id}>Open trip</a>
                            <button onClick={lambda { gone(n) }}>Dismiss</button>
                        </div>
                    </li>
                    for n in notes
                ]}
            </ul>
        </div>
            if len(notes) > 0
            else <span></span>}
        <div class="card">
            <h2>Your trips</h2>
            {<p class="muted">No trips yet. Start one below, or join one with its invite code.</p>
                if len(trips) == 0
                else <ul class="list">
                    {[
                        <li key={t.id}><a href={"/trip/" + t.id}>{t.name}</a> <span class="muted">
                                {t.currency}
                            </span></li>
                        for t in trips
                    ]}
                </ul>}
        </div>
        <form class="card" onSubmit={start}>
            <h2>Start a trip</h2>
            <label for="title">Trip name</label>
            <input id="title" value={title} onInput={lambda (e: any) { title = e.target.value; }} />
            <label for="currency">Currency (three letters)</label>
            <input
                id="currency"
                value={currency}
                maxLength="3"
                onInput={lambda (e: any) { currency = e.target.value; }}
            />
            <div class="row"><button class="primary" type="submit">Start trip</button></div>
        </form>
        <form class="card" onSubmit={join}>
            <h2>Join a trip</h2>
            <label for="invite">Invite code</label>
            <input
                id="invite"
                value={invite}
                onInput={lambda (e: any) { invite = e.target.value; }}
            />
            <div class="row"><button class="primary" type="submit">Join trip</button></div>
        </form>
        <p class="error">{said}</p>
    </section>;
}
