import from core.models { Event, Ticket }

glob events_by_code: dict[str, Event] = {};
glob tickets_by_id: dict[int, Ticket] = {};
glob next_ticket_id: int = 1;

def reset {
    events_by_code.clear();
    tickets_by_id.clear();
    next_ticket_id = 1;
}

def allocate_ticket_id -> int {
    id = next_ticket_id;
    next_ticket_id = next_ticket_id + 1;
    return id;
}
