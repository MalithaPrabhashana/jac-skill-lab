import store.state;
import from core.models { Tier, Ticket }
import from core.errors { SoldOut, UnknownTicket }
import from services.events { get_event, seats_left }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    event = get_event(code);
    if seats_left(code) <= 0 {
        raise SoldOut(f"No seats left for event: {code}");
    }
    price = event.price_for(tier);
    tid = store.state.next_id;
    ticket = Ticket(id=tid, event_code=code, holder=holder, tier=tier, price=price);
    store.state.tickets[tid] = ticket;
    store.state.next_id = tid + 1;
    return ticket;
}

def cancel(ticket_id: int) {
    if ticket_id not in store.state.tickets {
        raise UnknownTicket(f"Unknown ticket: {ticket_id}");
    }
    del store.state.tickets[ticket_id];
}
