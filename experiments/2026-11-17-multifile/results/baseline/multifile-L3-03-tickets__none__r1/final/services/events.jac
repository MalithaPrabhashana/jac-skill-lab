import from core.models { Event }
import from core.errors { UnknownEvent }
import from store.state { events_by_code, tickets_by_id }

def add_event(code: str, name: str, capacity: int, base_price: int) -> Event {
    event = Event(code=code, name=name, capacity=capacity, base_price=base_price);
    events_by_code[code] = event;
    return event;
}

def get_event(code: str) -> Event {
    if code not in events_by_code {
        raise UnknownEvent(code);
    }
    return events_by_code[code];
}

def seats_left(code: str) -> int {
    event = get_event(code);
    live = 0;
    for ticket in tickets_by_id.values() {
        if ticket.event_code == code {
            live += 1;
        }
    }
    return event.capacity - live;
}
