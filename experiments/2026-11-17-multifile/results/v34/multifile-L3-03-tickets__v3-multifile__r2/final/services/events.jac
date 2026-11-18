import from core.models { Event }
import from core.errors { UnknownEvent }
import from store.state { events, tickets }

def add_event(code: str, name: str, capacity: int, base_price: int) -> Event {
    ev = Event(code=code, name=name, capacity=capacity, base_price=base_price);
    events[code] = ev;
    return ev;
}

def get_event(code: str) -> Event {
    if (code not in events) {
        raise UnknownEvent(code);
    }
    return events[code];
}

def seats_left(code: str) -> int {
    ev = get_event(code);
    live = 0;
    for (k, t) in tickets.items() {
        if (t.event_code == code) {
            live += 1;
        }
    }
    return ev.capacity - live;
}
