import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { reset }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }
import from reports.sales { revenue }

test "booking_prices_and_seats" {
    reset();
    add_event("E1", "Event One", 2, 1000);
    t1 = book("E1", "Alice", Tier.STANDARD);
    t2 = book("E1", "Bob", Tier.VIP);
    assert t1.price == 1000;
    assert t2.price == 2000;
    assert seats_left("E1") == 0;
}

test "booking_raises_sold_out" {
    reset();
    add_event("E2", "Event Two", 1, 500);
    book("E2", "Alice", Tier.STANDARD);
    err = None;
    try {
        book("E2", "Bob", Tier.STANDARD);
    } except SoldOut as e {
        err = e;
    }
    assert err is not None;
}

test "cancel_frees_seat_and_removes_ticket" {
    reset();
    add_event("E3", "Event Three", 1, 300);
    t = book("E3", "Alice", Tier.STANDARD);
    cancel(t.id);
    assert seats_left("E3") == 1;
    assert revenue("E3") == 0;
    err = None;
    try {
        cancel(t.id);
    } except UnknownTicket as e {
        err = e;
    }
    assert err is not None;
}
