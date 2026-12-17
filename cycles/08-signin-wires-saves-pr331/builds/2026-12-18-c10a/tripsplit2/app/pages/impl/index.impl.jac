impl page -> JsxPage {
    has trips: list[TripCard] = [];
    has notices: list[Notice] = [];
    has loaded: bool = False;
    has choices: list[str] = ["EUR"];
    has title: str = "";
    has currency: str = "EUR";
    has made_problem: str = "";
    has code: str = "";
    has join_problem: str = "";
    has busy: bool = False;

    async def load {
        try {
            got: list[TripCard] = await my_trips();
            trips = got;
            told: list[Notice] = await my_reminders();
            notices = told;
            offered: list[str] = await currencies();
            choices = offered;
            loaded = True;
        } except RemoteError {
            loaded = False;
        }
    }

    async can with entry {
        await load();
    }

    async def make(e: any) {
        e.preventDefault();
        if title.strip() == "" {
            made_problem = "Give the trip a name.";
            return;
        }
        busy = True;
        made_problem = "";
        try {
            card: TripCard = await create_trip(title.strip(), currency);
            navigate("/trip/" + card.id);
        } except RemoteError as err {
            made_problem = err.detail;
        }
        busy = False;
    }

    async def dismiss(n: Notice) {
        try {
            left: list[Notice] = await dismiss_reminder(n.id);
            notices = left;
        } except RemoteError {
            await load();
        }
    }

    async def join(e: any) {
        e.preventDefault();
        if code.strip() == "" {
            join_problem = "Enter the invite code a member gave you.";
            return;
        }
        busy = True;
        join_problem = "";
        try {
            card: TripCard = await join_trip(code.strip());
            navigate("/trip/" + card.id);
        } except RemoteError as err {
            join_problem = err.detail;
        }
        busy = False;
    }

    return <Shell>
        <section class="reminders" aria-label="Reminders">
            {[
                <div class="reminder" role="status">
                    <span>
                        <strong>{n.text}</strong>
                        <Link to={"/trip/" + n.trip}>Settle up</Link>
                    </span>
                    <button
                        type="button"
                        class="ghost small"
                        onClick={lambda { dismiss(n) }}
                    >Dismiss</button>
                </div>
                for n in notices
            ]}
        </section>
        <div class="grid main-side">
            <section class="card">
                <h1>Your trips</h1>
                <p class="empty">
                    {"No trips yet. Start one, or join one with its invite code."
                        if loaded and len(trips) == 0
                        else ""}
                </p>
                <ul class="list">
                    {[
                        <li>
                            <Link to={"/trip/" + t.id} class="trip-link">
                                <span>
                                    <strong>{t.name}</strong>
                                    <span class="muted">{t.members} {"member"
                                            if t.members == 1
                                            else "members"} · {t.currency}</span>
                                </span>
                                <span
                                    class={"amount " + ("owed" if t.balance > 0 else ("owe" if t.balance < 0 else "muted"))}
                                >
                                    {("you're owed " + show_cents(t.balance))
                                        if t.balance > 0
                                        else (
                                            ("you owe " + show_cents(-t.balance))
                                                if t.balance < 0
                                                else "settled"
                                        )}
                                </span>
                            </Link>
                        </li>
                        for t in trips
                    ]}
                </ul>
            </section>
            <div>
                <form class="card" onSubmit={make}>
                    <h2>New trip</h2>
                    <label for="trip-name">Name</label>
                    <input
                        id="trip-name"
                        placeholder="Lisbon 2027"
                        value={title}
                        onInput={lambda (e: any) { title = e.target.value; }}
                    />
                    <label for="trip-currency">Currency</label>
                    <select
                        id="trip-currency"
                        value={currency}
                        onChange={lambda (e: any) { currency = e.target.value; }}
                    >
                        {[<option value={c} selected={c == currency}>{c}</option> for c in choices]}
                    </select>
                    <p class="error" role="alert">{made_problem}</p>
                    <button type="submit" disabled={busy}>Create trip</button>
                </form>
                <form class="card" onSubmit={join}>
                    <h2>Join a trip</h2>
                    <label for="trip-code">Invite code</label>
                    <input
                        id="trip-code"
                        placeholder="ABCD-EF23"
                        autocomplete="off"
                        value={code}
                        onInput={lambda (e: any) { code = e.target.value; }}
                    />
                    <p class="error" role="alert">{join_problem}</p>
                    <button type="submit" disabled={busy}>Join</button>
                </form>
            </div>
        </div>
    </Shell>;
}
