impl page -> JsxPage {
    has trips: list[TripCard] = [];
    has reminders: list[ReminderView] = [];
    has loaded: bool = False;
    has name: str = "";
    has currency: str = "EUR";
    has code: str = "";
    has error: str = "";

    async def load {
        try {
            trips = await my_trips();
            reminders = await my_reminders();
        } except RemoteError as e {
            error = e.detail;
        }
        loaded = True;
    }

    async can with entry {
        await load();
    }

    async def dismiss(rid: str) {
        error = "";
        try {
            await dismiss_reminder(rid);
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def start(e: any) {
        e.preventDefault();
        error = "";
        try {
            id = await start_trip(name, currency);
            navigate(f"/trip/{id}");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def join_code(e: any) {
        e.preventDefault();
        error = "";
        try {
            id = await join_trip(code);
            navigate(f"/trip/{id}");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <main>
        {<section>
            <h2>Reminders</h2>
            <ul>
                {[
                    <li>{r.text} <button onClick={lambda { dismiss(r.id) }}>Dismiss</button></li>
                    for r in reminders
                ]}
            </ul>
        </section>
            if len(reminders) > 0
            else None}
        <h2>Your trips</h2>
        {<p>Loading...</p> if not loaded else None}
        {<p>You are not in any trip yet.</p> if loaded and len(trips) == 0 else None}
        <ul>
            {[<li><Link to={f"/trip/{t.id}"}>{t.name}</Link> ({t.currency})</li> for t in trips]}
        </ul>
        <form onSubmit={start}>
            <h2>Start a trip</h2>
            <label>Name <input
                    value={name}
                    onInput={lambda (e: any) { name = e.target.value; }}
                /></label>
            <label>Currency <input
                    value={currency}
                    maxlength="3"
                    onInput={lambda (e: any) { currency = e.target.value; }}
                /></label>
            <button type="submit">Start trip</button>
        </form>
        <form onSubmit={join_code}>
            <h2>Join a trip</h2>
            <label>Invite code <input
                    value={code}
                    onInput={lambda (e: any) { code = e.target.value; }}
                /></label>
            <button type="submit">Join</button>
        </form>
        {<p role="alert">{error}</p> if error != "" else None}
    </main>;
}
