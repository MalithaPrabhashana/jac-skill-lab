import from core.models { Event }
import from core.errors { UnknownEvent }
import store.state;

def add_event(code: str, name: str, capacity: int, base_price: int) -> Event {
    e = Event(code=code, name=name, capacity=capacity, base_price=base_price);
    store.state.events[code] = e;
    return e;
}

def get_event(code: str) -> Event {
    if code not in store.state.events {
        raise UnknownEvent(code);
    }
    return store.state.events[code];
}

def seats_left(code: str) -> int {
    e = get_event(code);
    live = 0;
    for t in store.state.tickets.values() {
        if t.event_code == code {
            live += 1;
        }
    }
    return e.capacity - live;
}
