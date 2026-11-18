import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from services.events { add_event }
import from services.booking { book, cancel }
import store.state;

test "booking creates ticket and charges correct price" {
    store.state.reset();
    add_event("evt1", "Concert", 2, 1000);
    t1 = book("evt1", "Alice", Tier.STANDARD);
    t2 = book("evt1", "Bob", Tier.VIP);
    assert t1.price == 1000;
    assert t2.price == 2000;
    assert t1.id == 1;
    assert t2.id == 2;
}

test "sold out raises when no seats left" {
    store.state.reset();
    add_event("evt2", "Show", 1, 500);
    book("evt2", "Alice", Tier.STANDARD);
    err_raised = False;
    try {
        book("evt2", "Bob", Tier.STANDARD);
    } except SoldOut {
        err_raised = True;
    }
    assert err_raised;
}

test "cancel frees seat and removes ticket" {
    store.state.reset();
    add_event("evt3", "Play", 1, 300);
    t = book("evt3", "Alice", Tier.STANDARD);
    cancel(t.id);
    t2 = book("evt3", "Bob", Tier.STANDARD);
    assert t2.id == 2;
    err_raised = False;
    try {
        cancel(t.id);
    } except UnknownTicket {
        err_raised = True;
    }
    assert err_raised;
}
