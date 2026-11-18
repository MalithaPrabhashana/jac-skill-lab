import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }
import store.state;

test "booking a ticket reduces seats and prices correctly" {
    store.state.reset();
    add_event("gig", "Rock Gig", 2, 1000);
    t1 = book("gig", "Alice", Tier.STANDARD);
    assert t1.id == 1;
    assert t1.price == 1000;
    t2 = book("gig", "Bob", Tier.VIP);
    assert t2.id == 2;
    assert t2.price == 2000;
    assert seats_left("gig") == 0;
}

test "booking past capacity raises SoldOut" {
    store.state.reset();
    add_event("gig", "Rock Gig", 1, 1000);
    book("gig", "Alice", Tier.STANDARD);
    raised = False;
    try {
        book("gig", "Bob", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat and unknown ticket raises" {
    store.state.reset();
    add_event("gig", "Rock Gig", 1, 1000);
    t1 = book("gig", "Alice", Tier.STANDARD);
    assert seats_left("gig") == 0;
    cancel(t1.id);
    assert seats_left("gig") == 1;
    raised = False;
    try {
        cancel(t1.id);
    } except UnknownTicket {
        raised = True;
    }
    assert raised;
}
