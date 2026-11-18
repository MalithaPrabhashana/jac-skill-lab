import from core.models { Event }
import from core.errors { UnknownEvent }
import store.state;

def add_event(code: str, name: str, capacity: int, base_price: int) -> Event {
    event = Event(code=code, name=name, capacity=capacity, base_price=base_price);
    store.state.events[code] = event;
    return event;
}

def get_event(code: str) -> Event {
    if code not in store.state.events {
        raise UnknownEvent(code);
    }
    return store.state.events[code];
}

def seats_left(code: str) -> int {
    event = get_event(code);
    live = 0;
    for ticket in store.state.tickets.values() {
        if ticket.event_code == code {
            live += 1;
        }
    }
    return event.capacity - live;
}
