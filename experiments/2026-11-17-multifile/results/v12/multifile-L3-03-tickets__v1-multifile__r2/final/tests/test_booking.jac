import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { reset }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }

test "booking a seat reduces capacity and prices correctly" {
    reset();
    add_event("gig", "Gig Night", 2, 1000);
    t1 = book("gig", "alice", Tier.STANDARD);
    assert t1.id == 1;
    assert t1.price == 1000;
    t2 = book("gig", "bob", Tier.VIP);
    assert t2.id == 2;
    assert t2.price == 2000;
    assert seats_left("gig") == 0;
}

test "booking beyond capacity raises SoldOut" {
    reset();
    add_event("gig", "Gig Night", 1, 1000);
    book("gig", "alice", Tier.STANDARD);
    raised = False;
    try {
        book("gig", "bob", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat and unknown ticket raises" {
    reset();
    add_event("gig", "Gig Night", 1, 1000);
    t1 = book("gig", "alice", Tier.STANDARD);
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
