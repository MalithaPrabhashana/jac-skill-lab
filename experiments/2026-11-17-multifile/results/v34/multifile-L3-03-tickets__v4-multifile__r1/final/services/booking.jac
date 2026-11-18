import store.state;
import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import from services.events { get_event, seats_left }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    event = get_event(code);
    if seats_left(code) <= 0 {
        raise SoldOut(code);
    }
    ticket = Ticket(
        id=store.state.next_id,
        event_code=code,
        holder=holder,
        tier=tier,
        price=event.price_for(tier)
    );
    store.state.tickets[ticket.id] = ticket;
    store.state.next_id = store.state.next_id + 1;
    return ticket;
}

def cancel(ticket_id: int) {
    if ticket_id not in store.state.tickets {
        raise UnknownTicket(ticket_id);
    }
    store.state.tickets.pop(ticket_id);
}
