import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { tickets_by_id, allocate_ticket_id }
import from services.events { get_event, seats_left }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    event = get_event(code);
    if seats_left(code) <= 0 {
        raise SoldOut(code);
    }
    ticket = Ticket(
        id=allocate_ticket_id(),
        event_code=code,
        holder=holder,
        tier=tier,
        price=event.price_for(tier)
    );
    tickets_by_id[ticket.id] = ticket;
    return ticket;
}

def cancel(ticket_id: int) {
    if ticket_id not in tickets_by_id {
        raise UnknownTicket(ticket_id);
    }
    del tickets_by_id[ticket_id];
}
