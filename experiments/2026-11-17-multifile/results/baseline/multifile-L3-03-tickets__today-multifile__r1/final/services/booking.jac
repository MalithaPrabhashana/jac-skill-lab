import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import store.state as state;
import services.events as events_svc;

def book(code: str, holder: str, tier: Tier) -> Ticket {
    ev = events_svc.get_event(code);
    if events_svc.seats_left(code) <= 0 {
        raise SoldOut(code);
    }
    ticket_id: int = state.next_id;
    state.next_id += 1;
    price: int = ev.price_for(tier);
    ticket = Ticket(id=ticket_id, event_code=code, holder=holder, tier=tier, price=price);
    state.tickets[ticket_id] = ticket;
    return ticket;
}

def cancel(ticket_id: int) {
    if ticket_id not in state.tickets {
        raise UnknownTicket(ticket_id);
    }
    state.tickets.pop(ticket_id);
}
