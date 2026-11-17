import from core.models { Event }
import from core.errors { UnknownEvent }
import store.state as state;

def add_event(code: str, name: str, capacity: int, base_price: int) -> Event {
    ev = Event(code=code, name=name, capacity=capacity, base_price=base_price);
    state.events[code] = ev;
    return ev;
}

def get_event(code: str) -> Event {
    if code not in state.events {
        raise UnknownEvent(code);
    }
    return state.events[code];
}

def seats_left(code: str) -> int {
    ev = get_event(code);
    live: int = 0;
    for t in state.tickets.values() {
        if t.event_code == code {
            live += 1;
        }
    }
    return ev.capacity - live;
}
