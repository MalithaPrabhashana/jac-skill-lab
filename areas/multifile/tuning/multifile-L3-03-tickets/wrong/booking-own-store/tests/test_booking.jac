import from core.models { Tier }
import from core.errors { SoldOut }
import from store.state { reset }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }

test "booking takes a seat" {
    reset();
    add_event("e1", "Gig", 2, 1000);
    t = book("e1", "ann", Tier.VIP);
    assert t.price == 2000;
    assert seats_left("e1") == 1;
}

test "sold out raises" {
    reset();
    add_event("e1", "Gig", 1, 1000);
    book("e1", "ann", Tier.STANDARD);
    raised = False;
    try {
        book("e1", "bob", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat" {
    reset();
    add_event("e1", "Gig", 1, 1000);
    t = book("e1", "ann", Tier.STANDARD);
    cancel(t.id);
    assert seats_left("e1") == 1;
}
