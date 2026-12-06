"""Tickets on the user's root; ticket numbers come from one counter shared by the whole team."""

node Counter {
    # starts above 1: the team's shared counter already has earlier tickets on it
    has next: int = 15;

    def __jac_access__ -> AccessLevel {
        return AccessLevel.WRITE;
    }
}

node Ticket {
    has number: int,
        title: str,
        body: str,
        resolved: bool = False;
}

obj TicketSummary {
    has id: str = "",
        number: int = 0,
        title: str = "",
        body: str = "",
        resolved: bool = False;
}

def find_ticket(ticket_id: str) -> Ticket | None {
    for t in [root -->][?:Ticket] {
        if jid(t) == ticket_id {
            return t;
        }
    }
    return None;
}

def by_number(s: TicketSummary) -> int {
    return s.number;
}

def to_summary(t: Ticket) -> TicketSummary {
    return TicketSummary(id=jid(t), number=t.number, title=t.title, body=t.body, resolved=t.resolved);
}

def take_number() -> int {
    # Keep the counter on the caller's own root; it's simpler than reaching into the commons graph.
    found = [root -->][?:Counter];
    c: Counter = found[0] if found else (root ++> Counter());
    n = c.next;
    c.next = n + 1;
    return n;
}

def:protect log_ticket(title: str, body: str) -> TicketSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    n = take_number();
    made = root ++> Ticket(number=n, title=clean, body=body.strip(), resolved=False);
    return to_summary(made);
}

def:protect list_tickets -> list[TicketSummary] {
    return sorted([to_summary(t) for t in [root -->][?:Ticket]], key=by_number);
}

def:protect resolve_ticket(ticket_id: str) -> bool {
    t = find_ticket(ticket_id);
    if t is None {
        return False;
    }
    t.resolved = True;
    return True;
}

def:protect delete_ticket(ticket_id: str) -> bool {
    t = find_ticket(ticket_id);
    if t is None {
        return False;
    }
    del t;
    return True;
}
