import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import from services.events { get_event, seats_left }
import store.state;

def book(code: str, holder: str, tier: Tier) -> Ticket {
    e = get_event(code);
    if seats_left(code) <= 0 {
        raise SoldOut(code);
    }
    price = e.price_for(tier);
    t = Ticket(id=store.state.next_id, event_code=code, holder=holder, tier=tier, price=price);
    store.state.tickets[t.id] = t;
    store.state.next_id += 1;
    return t;
}

def cancel(ticket_id: int) {
    if ticket_id not in store.state.tickets {
        raise UnknownTicket(ticket_id);
    }
    del store.state.tickets[ticket_id];
}
