import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { tickets, take_next_id }
import from services.events { get_event, seats_left }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    ev = get_event(code);
    if (seats_left(code) <= 0) {
        raise SoldOut(code);
    }
    price = ev.price_for(tier);
    tid = take_next_id();
    t = Ticket(id=tid, event_code=code, holder=holder, tier=tier, price=price);
    tickets[tid] = t;
    return t;
}

def cancel(ticket_id: int) {
    if (ticket_id not in tickets) {
        raise UnknownTicket(ticket_id);
    }
    tickets.pop(ticket_id);
}
