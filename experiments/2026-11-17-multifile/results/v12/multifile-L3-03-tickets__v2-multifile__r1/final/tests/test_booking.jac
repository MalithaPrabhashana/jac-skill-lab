import from services.events { add_event }
import from services.booking { book, cancel }
import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import store.state;

test "booking creates ticket and charges VIP double" {
    store.state.reset();
    add_event("A1", "Show", 2, 1000);
    t1 = book("A1", "Alice", Tier.STANDARD);
    t2 = book("A1", "Bob", Tier.VIP);
    assert t1.price == 1000;
    assert t2.price == 2000;
    assert t1.id == 1;
    assert t2.id == 2;
}

test "sold out raises" {
    store.state.reset();
    add_event("A2", "Small", 1, 500);
    book("A2", "Alice", Tier.STANDARD);
    err = None;
    try {
        book("A2", "Bob", Tier.STANDARD);
    } except SoldOut as e {
        err = e;
    }
    assert err is not None;
}

test "cancel frees seat and unknown ticket raises" {
    store.state.reset();
    add_event("A3", "Gig", 1, 700);
    t = book("A3", "Alice", Tier.STANDARD);
    cancel(t.id);
    t2 = book("A3", "Bob", Tier.STANDARD);
    assert t2.id == 2;
    err = None;
    try {
        cancel(t.id);
    } except UnknownTicket as e {
        err = e;
    }
    assert err is not None;
}
