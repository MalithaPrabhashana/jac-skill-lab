import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { reset }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }

test "booking books a ticket and uses capacity" {
    reset();
    add_event("SHOW", "The Show", 5, 1000);

    ticket = book("SHOW", "Alice", Tier.STANDARD);

    assert ticket.id == 1;
    assert ticket.price == 1000;
    assert seats_left("SHOW") == 4;
}

test "booking vip pays double and raises when sold out" {
    reset();
    add_event("SMALL", "Small Show", 1, 1000);

    vip_ticket = book("SMALL", "Bob", Tier.VIP);
    assert vip_ticket.price == 2000;

    raised = False;
    try {
        book("SMALL", "Carol", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat and unknown ticket raises" {
    reset();
    add_event("GIG", "The Gig", 2, 500);

    ticket = book("GIG", "Dave", Tier.STANDARD);
    assert seats_left("GIG") == 1;

    cancel(ticket.id);
    assert seats_left("GIG") == 2;

    raised = False;
    try {
        cancel(ticket.id);
    } except UnknownTicket {
        raised = True;
    }
    assert raised;
}
