import from core.models { Event, Ticket }

glob events: dict[str, Event] = {};
glob tickets: dict[int, Ticket] = {};
glob next_ticket_id: int = 1;

def reset {
    events.clear();
    tickets.clear();
    next_ticket_id = 1;
}

def take_ticket_id -> int {
    id = next_ticket_id;
    next_ticket_id = id + 1;
    return id;
}
