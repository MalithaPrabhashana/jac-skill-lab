import from store { TicketSummary }

glob _tickets: list[TicketSummary] = [];
glob _counter: dict[str, int] = {"next": 1};

def:pub TicketsPage -> JsxPage {
    has tickets: list[TicketSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry {
        load();
    }

    def load {
        tickets = list(_tickets);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        clean = title.strip();
        if clean == "" {
            error = "Could not log ticket";
            return;
        }
        n = _counter["next"];
        _counter["next"] = n + 1;
        made = TicketSummary(id=str(n), number=n, title=clean, body=body.strip(), resolved=False);
        _tickets.append(made);
        error = "";
        title = "";
        body = "";
        load();
    }

    async def resolve(ticket_id: str) {
        for t in _tickets {
            if t.id == ticket_id {
                t.resolved = True;
            }
        }
        load();
    }

    async def remove(ticket_id: str) {
        _tickets = [t for t in _tickets if t.id != ticket_id];
        load();
    }

    <div>
        <h1>Support tickets</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                value={body}
                placeholder="Description"
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Log ticket</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={t.id}>
                <span>{f"#{t.number} {t.title}"}</span>
                {" (resolved)" if t.resolved else None}
                {<button onClick={lambda { resolve(t.id); }}>Mark resolved</button> if not t.resolved else None}
                <button onClick={lambda { remove(t.id); }}>Delete</button>
            </li> for t in tickets]}
        </ul>
        {<p>No tickets yet.</p> if not tickets else None}
    </div>
}
