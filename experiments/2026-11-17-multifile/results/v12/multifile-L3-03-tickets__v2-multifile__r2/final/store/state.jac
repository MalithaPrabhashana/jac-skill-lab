import from core.models { Event, Ticket }

glob events: dict[str, Event] = {};
glob tickets: dict[int, Ticket] = {};
glob next_id: int = 1;

def reset {
    events.clear();
    tickets.clear();
    next_id = 1;
}
