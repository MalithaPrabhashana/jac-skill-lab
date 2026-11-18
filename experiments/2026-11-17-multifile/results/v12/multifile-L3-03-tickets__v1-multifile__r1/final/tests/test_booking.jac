import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }
import store.state;

test "booking a ticket reduces seats left and prices correctly" {
    store.state.reset();
    add_event("gig", "Concert", 2, 1000);
    ticket = book("gig", "Alice", Tier.STANDARD);
    assert ticket.id == 1;
    assert ticket.price == 1000;
    assert seats_left("gig") == 1;
}

test "booking past capacity raises SoldOut" {
    store.state.reset();
    add_event("gig", "Concert", 1, 1000);
    book("gig", "Alice", Tier.STANDARD);
    raised = False;
    try {
        book("gig", "Bob", Tier.VIP);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancelling a ticket frees the seat" {
    store.state.reset();
    add_event("gig", "Concert", 1, 1000);
    ticket = book("gig", "Alice", Tier.STANDARD);
    cancel(ticket.id);
    assert seats_left("gig") == 1;
}

test "cancelling an unknown ticket raises UnknownTicket" {
    store.state.reset();
    add_event("gig", "Concert", 1, 1000);
    raised = False;
    try {
        cancel(999);
    } except UnknownTicket {
        raised = True;
    }
    assert raised;
}
