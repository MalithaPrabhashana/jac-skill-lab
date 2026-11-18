import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { tickets, allocate_ticket_id }
import from services.events { get_event }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    event = get_event(code);
    live = len([t for t in tickets.values() if t.event_code == code]);
    if live >= event.capacity {
        raise SoldOut(code);
    }
    ticket = Ticket(
        id=allocate_ticket_id(),
        event_code=code,
        holder=holder,
        tier=tier,
        price=event.price_for(tier)
    );
    tickets[ticket.id] = ticket;
    return ticket;
}

def cancel(ticket_id: int) {
    if ticket_id not in tickets {
        raise UnknownTicket(ticket_id);
    }
    del tickets[ticket_id];
}
