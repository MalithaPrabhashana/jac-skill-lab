import from core.models { Tier, Ticket }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { next_ticket_id }

glob tickets: dict[int, Ticket] = {};
import from services.events { get_event, seats_left }

def book(code: str, holder: str, tier: Tier) -> Ticket {
    ev = get_event(code);
    if seats_left(code) <= 0 {
        raise SoldOut(f"{code} is sold out");
    }
    t = Ticket(
        id=next_ticket_id(),
        event_code=code,
        holder=holder,
        tier=tier,
        price=ev.price_for(tier)
    );
    tickets[t.id] = t;
    return t;
}

def cancel(ticket_id: int) {
    if ticket_id not in tickets {
        raise UnknownTicket(f"no ticket {ticket_id}");
    }
    del tickets[ticket_id];
}
