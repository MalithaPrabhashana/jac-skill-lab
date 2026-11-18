import from core.models { Event, Ticket }

glob events: dict[str, Event] = {};
glob tickets: dict[int, Ticket] = {};
glob counter: dict[str, int] = {"next_id": 1};

def next_ticket_id -> int {
    tid = counter["next_id"];
    counter["next_id"] = tid + 1;
    return tid;
}

def reset {
    events.clear();
    tickets.clear();
    counter["next_id"] = 1;
}
