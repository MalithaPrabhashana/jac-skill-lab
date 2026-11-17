import from services.events { add_event }
import from services.booking { book, cancel }
import from core.models { Tier }
import from core.errors { SoldOut }
import from store.state { reset }

test "book creates ticket with correct price and sequential ids" {
    reset();
    add_event("E1", "Concert", 2, 1000);
    t1 = book("E1", "Alice", Tier.STANDARD);
    t2 = book("E1", "Bob", Tier.VIP);
    assert t1.id == 1;
    assert t1.price == 1000;
    assert t2.id == 2;
    assert t2.price == 2000;
}

test "booking past capacity raises SoldOut" {
    reset();
    add_event("E2", "Show", 1, 500);
    book("E2", "Bob", Tier.STANDARD);
    raised = False;
    try {
        book("E2", "Carl", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat for a new booking" {
    reset();
    add_event("E3", "Play", 1, 700);
    t = book("E3", "Dana", Tier.STANDARD);
    cancel(t.id);
    t2 = book("E3", "Eve", Tier.STANDARD);
    assert t2.price == 700;
}
