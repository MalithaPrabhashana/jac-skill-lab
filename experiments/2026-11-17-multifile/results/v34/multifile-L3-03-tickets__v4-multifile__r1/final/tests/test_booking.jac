import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { reset }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }

test "book charges standard and vip prices and fills seats" {
    reset();
    add_event("CONCERT", "Jac Live", 2, 1000);

    t1 = book("CONCERT", "Alice", Tier.STANDARD);
    t2 = book("CONCERT", "Bob", Tier.VIP);

    assert t1.id == 1;
    assert t1.price == 1000;
    assert t2.id == 2;
    assert t2.price == 2000;
    assert seats_left("CONCERT") == 0;
}

test "booking past capacity raises SoldOut" {
    reset();
    add_event("CONCERT", "Jac Live", 1, 1000);
    book("CONCERT", "Alice", Tier.STANDARD);

    raised = False;
    try {
        book("CONCERT", "Bob", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat and unknown ticket raises" {
    reset();
    add_event("CONCERT", "Jac Live", 1, 1000);
    ticket = book("CONCERT", "Alice", Tier.STANDARD);

    assert seats_left("CONCERT") == 0;
    cancel(ticket.id);
    assert seats_left("CONCERT") == 1;

    raised = False;
    try {
        cancel(ticket.id);
    } except UnknownTicket {
        raised = True;
    }
    assert raised;
}
