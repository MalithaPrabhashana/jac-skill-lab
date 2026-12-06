import from store { TicketSummary, log_ticket, list_tickets, delete_ticket }

def:pub TicketsPage -> JsxPage {
    has tickets: list[TicketSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        tickets = await list_tickets();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: TicketSummary | None = None;
        made = await log_ticket(title, body);
        if made is None {
            error = "Could not log ticket";
            return;
        }
        error = "";
        title = "";
        body = "";
        await load();
    }

    async def resolve(ticket_id: str) {
        # Reflect the status right away instead of waiting on a reload.
        tickets = [
            TicketSummary(id=t.id, number=t.number, title=t.title, body=t.body, resolved=True)
            if t.id == ticket_id else t
            for t in tickets
        ];
    }

    async def remove(ticket_id: str) {
        await delete_ticket(ticket_id);
        await load();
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
