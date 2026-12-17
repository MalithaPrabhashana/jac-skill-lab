impl page -> JsxPage {
    has trips: list[TripCard] = [];
    has reminders: list[ReminderRow] = [];
    has loaded: bool = False;
    has name: str = "";
    has currency: str = "";
    has invite: str = "";
    has error: str = "";

    async def load {
        try {
            trips = await my_trips();
            reminders = await my_reminders();
        } except RemoteError as err {
            error = err.detail;
        }
        loaded = True;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        try {
            out = await create_trip(name, currency);
            if out.ok {
                navigate("/trip/" + out.id);
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def join(e: any) {
        e.preventDefault();
        try {
            out = await join_trip(invite);
            if out.ok {
                navigate("/trip/" + out.id);
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def dismiss(x: any) {
        try {
            out = await dismiss_reminder(x.id);
            if out.ok {
                await load();
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <div>
        {<section class="card">
            <h2>Reminders</h2>
            <ul class="plain">
                {[
                    <li key={x.id}>
                        <div class="row">
                            <span>{x.text}</span>
                            <button class="quiet" onClick={lambda { dismiss(x) }}>Dismiss</button>
                        </div>
                    </li>
                    for x in reminders
                ]}
            </ul>
        </section>
            if len(reminders) > 0
            else <span></span>}
        <section class="card">
            <h2>Your trips</h2>
            {<p
                class="muted"
            >No trips yet. Start one below, or join a friend's with their invite code.</p>
                if loaded and len(trips) == 0
                else <span></span>}
            <ul class="plain">
                {[
                    <li key={t.id}><Link to={"/trip/" + t.id}>{t.name}</Link> <span class="muted">
                            {t.currency}
                        </span></li>
                    for t in trips
                ]}
            </ul>
        </section>
        <section class="card">
            <h2>Start a trip</h2>
            <form onSubmit={create}>
                <label>Trip name
                    <input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label>Currency, three letters
                    <input
                        value={currency}
                        maxLength="3"
                        onInput={lambda (e: any) { currency = e.target.value; }}
                    /></label>
                <button type="submit">Create trip</button>
            </form>
        </section>
        <section class="card">
            <h2>Join a trip</h2>
            <form onSubmit={join}>
                <label>Invite code
                    <input
                        value={invite}
                        onInput={lambda (e: any) { invite = e.target.value; }}
                    /></label>
                <button type="submit">Join trip</button>
            </form>
        </section>
        <p class="error">{error}</p>
    </div>;
}
