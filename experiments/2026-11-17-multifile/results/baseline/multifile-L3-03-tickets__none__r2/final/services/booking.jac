import from core.models { Ticket, Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { tickets, take_ticket_id }
import from services.events { get_event, seats_left }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    event = get_event(code);
    if seats_left(code) <= 0 {
        raise SoldOut(code);
    }
    price = event.price_for(tier);
    id = take_ticket_id();
    ticket = Ticket(id=id, event_code=code, holder=holder, tier=tier, price=price);
    tickets[id] = ticket;
    return ticket;
}

def cancel(ticket_id: int) {
    if ticket_id not in tickets {
        raise UnknownTicket(ticket_id);
    }
    tickets.pop(ticket_id);
}
