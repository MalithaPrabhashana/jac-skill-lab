impl page -> JsxPage {
    has notices: list[NoticeLine] = [];
    has trips: list[TripRow] = [];
    has title: str = "";
    has currency: str = "EUR";
    has code: str = "";
    has error: str = "";

    async def load {
        trips = await my_trips();
        notices = await my_reminders();
    }

    async def start(e: any) {
        e.preventDefault();
        error = "";
        try {
            made: TripRow = await create_trip(title, currency);
            title = "";
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def join(e: any) {
        e.preventDefault();
        error = "";
        try {
            found: TripRow = await join_trip(code);
            code = "";
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def dismiss(id: str) {
        error = "";
        try {
            await dismiss_reminder(id);
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async can with entry {
        try {
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <section>
        {""
            if not notices
            else <div class="notices">
                <h2>Reminders</h2>
                <ul class="list">
                    {[
                        <li class="card row">
                            <span class="item">{n.text}</span>
                            <button
                                class="ghost"
                                onClick={lambda { dismiss(n.id) }}
                            >Dismiss</button>
                        </li>
                        for n in notices
                    ]}
                </ul>
            </div>}
        <h1>Your trips</h1>
        <p class="error">{error}</p>
        <ul class="list">
            {[
                <li class="card" key={t.id}><Link to={"/trip/" + t.id}>{t.name}</Link> <span
                        class="meta"
                    >{t.currency}, {t.members} {"member"
                            if t.members == 1
                            else "members"}</span></li>
                for t in trips
            ]}
        </ul>
        {""
            if trips
            else <p
                class="lede"
            >No trips yet. Start one below, or join a friend's with their invite code.</p>}
        <div class="forms">
            <form class="card stack" onSubmit={start}>
                <h2>Start a trip</h2>
                <label>Trip name<input
                        value={title}
                        onInput={lambda (e: any) { title = e.target.value; }}
                        required
                    /></label>
                <label>Currency<input
                        value={currency}
                        maxlength="3"
                        onInput={lambda (e: any) { currency = e.target.value; }}
                        required
                    /></label>
                <button type="submit">Start trip</button>
            </form>
            <form class="card stack" onSubmit={join}>
                <h2>Join a trip</h2>
                <label>Invite code<input
                        value={code}
                        onInput={lambda (e: any) { code = e.target.value; }}
                        required
                    /></label>
                <button type="submit">Join trip</button>
            </form>
        </div>
    </section>;
}
