import from core.models { Event }
import from core.errors { UnknownEvent }
import from store.state { events, tickets }

def add_event(code: str, name: str, capacity: int, base_price: int) -> Event {
    event = Event(code=code, name=name, capacity=capacity, base_price=base_price);
    events[code] = event;
    return event;
}

def get_event(code: str) -> Event {
    if code not in events {
        raise UnknownEvent(code);
    }
    return events[code];
}

def seats_left(code: str) -> int {
    event = get_event(code);
    live = 0;
    for t in tickets.values() {
        if t.event_code == code {
            live += 1;
        }
    }
    return event.capacity - live;
}
