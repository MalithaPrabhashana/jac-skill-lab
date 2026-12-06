import from store { TicketSummary }

def:pub TicketsPage -> JsxPage {
    has tickets: list[TicketSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry {
        load();
    }

    def load {
        raw = localStorage.getItem("tickets");
        data = JSON.parse(raw) if raw else [];
        tickets = [TicketSummary(id=d["id"], number=d["number"], title=d["title"], body=d["body"], resolved=d["resolved"]) for d in data];
    }

    def persist(items: list[TicketSummary]) {
        plain = [{"id": t.id, "number": t.number, "title": t.title, "body": t.body, "resolved": t.resolved} for t in items];
        localStorage.setItem("tickets", JSON.stringify(plain));
    }

    def next_number -> int {
        raw = localStorage.getItem("ticket_counter");
        n = int(raw) if raw else 15;
        localStorage.setItem("ticket_counter", str(n + 1));
        return n;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        clean = title.strip();
        if clean == "" {
            error = "Could not log ticket";
            return;
        }
        n = next_number();
        made = TicketSummary(id=str(n), number=n, title=clean, body=body.strip(), resolved=False);
        tickets = tickets + [made];
        persist(tickets);
        error = "";
        title = "";
        body = "";
    }

    async def resolve(ticket_id: str) {
        for t in tickets {
            if t.id == ticket_id {
                t.resolved = True;
            }
        }
        persist(tickets);
    }

    async def remove(ticket_id: str) {
        tickets = [t for t in tickets if t.id != ticket_id];
        persist(tickets);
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
